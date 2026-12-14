#!/usr/bin/env python3
"""A local stand-in for Mailbox.bot's REST API, for mailbox_contract_test.sh.

It serves the shapes Mailbox.bot documents (mailbox.bot/llms-full.txt, read
2026-12-14), not what mailbox.sh happens to want, so the test checks the script
against the provider's contract:

  GET  /v1/agents/{id}/instructions  -> {"version": 3, ...}
  POST /v1/mail (multipart)          -> X-Mailbox-MD-Version missing: 400 MAILBOX_MD_VERSION_REQUIRED
                                        stale: 409 MAILBOX_MD_VERSION_MISMATCH
                                        dry_run=true: 200 {cost_cents, cost_display,
                                          credits_required_cents, cost_breakdown, dry_run: true, ...}
                                        sk_agent_test_ key: cost_cents 0 + estimated_live_cost_cents
                                        over X-Max-Cost-Cents: 422, no record, nothing spent
                                        otherwise: 201 {"outbound_mail": {...}}, credits debited
  GET  /v1/credits                   -> {"credits": {...}}

Every request is appended to $STUB_LOG as one JSON line, and the credits spent
are kept there too, so a test can prove what was (and was not) sent.

usage: mailbox_stub.py <cert.pem> <key.pem> <port-file> <log-file>
env:   STUB_BUMP_ON_SEND=<cents>  the live price rises by this much between the
       dry run and the send (to reach the server's own 422 cap check)
"""
import email.parser
import email.policy
import http.server
import json
import os
import ssl
import sys
import uuid

MD_VERSION = "3"
PRICES = {"first_class": 200, "certified": 1200, "certified_return_receipt": 1500, "priority": 1100}
REQUIRED = ["recipient_line1", "recipient_city", "recipient_state", "recipient_zip"]
cert, key, port_file, log_file = sys.argv[1:5]
BUMP = int(os.environ.get("STUB_BUMP_ON_SEND") or 0)
state = {"balance_cents": 5000, "spent_cents": 0}


def usd(c):
    return "$%d.%02d" % (c // 100, c % 100)


class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def send_json(self, code, body, extra=None):
        data = json.dumps(body).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        for k, v in (extra or {}).items():
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(data)

    def record(self, **kw):
        line = {"method": self.command, "path": self.path,
                "md_version": self.headers.get("X-Mailbox-MD-Version"),
                "max_cost": self.headers.get("X-Max-Cost-Cents"),
                "idempotency_key": self.headers.get("Idempotency-Key"),
                "spent_cents": state["spent_cents"]}
        line.update(kw)
        with open(log_file, "a") as f:
            f.write(json.dumps(line) + "\n")

    def auth(self):
        a = self.headers.get("Authorization", "")
        if a.startswith("Bearer sk_agent_test_"):
            return "test"
        if a.startswith("Bearer sk_agent_"):
            return "live"
        self.record(outcome=401)
        self.send_json(401, {"error": "Invalid API key", "reason": "invalid_key"})
        return None

    def route(self):
        p = self.path.split("?")[0]
        return p[4:] if p.startswith("/api/") else p

    def do_GET(self):
        mode = self.auth()
        if not mode:
            return
        p = self.route()
        if p.startswith("/v1/agents/") and p.endswith("/instructions"):
            self.record(outcome=200)
            return self.send_json(200, {"version": int(MD_VERSION), "hash": "h", "source": "platform_fallback"})
        if p == "/v1/credits":
            self.record(outcome=200)
            return self.send_json(200, {"credits": {"balance_cents": state["balance_cents"],
                                                    "balance_display": usd(state["balance_cents"]),
                                                    "billing_url": "https://mailbox.bot/dashboard/billing"}})
        self.record(outcome=404)
        self.send_json(404, {"error": "Not found"})

    def do_POST(self):
        mode = self.auth()
        length = int(self.headers.get("Content-Length") or 0)
        raw = self.rfile.read(length)
        if not mode:
            return
        if self.route() != "/v1/mail":
            self.record(outcome=404)
            return self.send_json(404, {"error": "Not found"})
        ctype = self.headers.get("Content-Type", "")
        if not ctype.startswith("multipart/form-data"):
            self.record(outcome=400)
            return self.send_json(400, {"error": "multipart/form-data required", "retryable": False,
                                        "suggested_action": "Send the document as multipart form data."})
        msg = email.parser.BytesParser(policy=email.policy.HTTP).parsebytes(
            b"Content-Type: " + ctype.encode() + b"\r\n\r\n" + raw)
        form, doc = {}, None
        for part in msg.iter_parts():
            name = part.get_param("name", header="content-disposition")
            if name == "document":
                doc = part.get_filename()
            else:
                form[name] = part.get_payload(decode=True).decode()
        dry = form.get("dry_run") == "true"
        fields = {k: v for k, v in form.items()}
        ver = self.headers.get("X-Mailbox-MD-Version")
        if ver is None:
            self.record(outcome=400, dry_run=dry, form=fields)
            return self.send_json(400, {"error": "X-Mailbox-MD-Version header is required",
                                        "code": "MAILBOX_MD_VERSION_REQUIRED", "retryable": False,
                                        "suggested_action": "Fetch GET /v1/agents/{agentId}/instructions and send its version."})
        if ver != MD_VERSION:
            self.record(outcome=409, dry_run=dry, form=fields)
            return self.send_json(409, {"error": "MAILBOX.md version is stale", "code": "MAILBOX_MD_VERSION_MISMATCH",
                                        "retryable": True, "suggested_action": "Re-fetch instructions and retry."})
        missing = [k for k in REQUIRED if not form.get(k)] + ([] if doc else ["document"])
        cls = form.get("mail_class", "first_class")
        if missing or cls not in PRICES:
            self.record(outcome=400, dry_run=dry, form=fields)
            return self.send_json(400, {"error": "Validation failed", "retryable": False,
                                        "suggested_action": "Fix the listed fields.",
                                        "fields": [{"path": k, "message": "required"} for k in missing]})
        live = PRICES[cls] + (0 if dry else BUMP)
        breakdown = {"handling_cents": 250, "printing_cents": 40, "printing_per_page_cents": 40,
                     "postage_cents": live - 290, "page_count": 1}
        cost = 0 if mode == "test" else live
        priced = {"cost_cents": cost, "cost_display": usd(cost), "credits_required_cents": cost,
                  "cost_breakdown": breakdown, "page_count": 1, "mail_class": cls,
                  "test_mode": mode == "test"}
        if mode == "test":
            priced["estimated_live_cost_cents"] = live
        hdr = {"X-Test-Mode": "true" if mode == "test" else "false"}
        if dry:
            self.record(outcome=200, dry_run=True, form=fields)
            return self.send_json(200, dict(priced, dry_run=True, warnings=[], human_review={
                "summary": "%s to %s, %s - 1 page - %s" % (cls, form.get("recipient_name", ""), form["recipient_city"], usd(cost)),
                "charge_status": "dry_run_no_spend", "document_preview_url": None,
                "next_step": "Show this quote to the human. If they approve, submit again with dry_run=false."}), hdr)
        cap = self.headers.get("X-Max-Cost-Cents")
        if cap is not None and cost > int(cap):
            self.record(outcome=422, dry_run=False, form=fields)
            return self.send_json(422, {"error": "Cost %d cents exceeds your X-Max-Cost-Cents limit of %s cents." % (cost, cap),
                                        "retryable": False,
                                        "suggested_action": "Reduce page count, change mail_class, or increase X-Max-Cost-Cents."})
        state["spent_cents"] += cost
        state["balance_cents"] -= cost
        self.record(outcome=201, dry_run=False, form=fields)
        self.send_json(201, {"outbound_mail": dict(priced, id=str(uuid.uuid4()), status="submitted",
                                                   recipient_name=form.get("recipient_name"),
                                                   credit_balance_cents=state["balance_cents"],
                                                   human_review={"charge_status": "submitted_credit_debited"})}, hdr)


srv = http.server.HTTPServer(("127.0.0.1", 0), H)
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(cert, key)
srv.socket = ctx.wrap_socket(srv.socket, server_side=True)
with open(port_file + ".tmp", "w") as f:
    f.write(str(srv.server_address[1]))
os.rename(port_file + ".tmp", port_file)
srv.serve_forever()
