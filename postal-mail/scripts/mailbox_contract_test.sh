#!/usr/bin/env bash
# Contract test for mailbox.sh: the real script, real curl and real HTTPS against
# mailbox_stub.py, a local server that answers in the shapes Mailbox.bot's own
# docs give (see its header). Nothing leaves the box and no letter is mailed.
#
# It stands in for a live sandbox dry run: every Mailbox.bot key, test keys too,
# needs the owner's phone check first, so the first owner's own key is the live
# check. What it proves: a quote reads both price fields, a send carries
# X-Max-Cost-Cents equal to the quote the owner said yes to, a send with no yes
# never reaches the server (and the arm goes red when that ask is removed), and a
# price over the cap is refused by the server with nothing spent.
#
# Needs: bash, curl, jq, openssl, python3.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d); stub_pid=""
trap '[[ -n "$stub_pid" ]] && kill "$stub_pid" 2>/dev/null; rm -rf "$T"' EXIT
pass=0 fail=0
ok() { pass=$((pass+1)); printf 'ok   - %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL - %s\n   %s\n' "$1" "${2:-}"; }
for c in curl jq openssl python3; do command -v "$c" >/dev/null || { echo "missing $c"; exit 1; }; done

openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj /CN=127.0.0.1 \
  -addext subjectAltName=IP:127.0.0.1 -keyout "$T/key.pem" -out "$T/cert.pem" >/dev/null 2>&1 \
  || { echo "openssl could not make a test certificate"; exit 1; }

start_stub() { # start_stub [VAR=value...]: a fresh server, fresh ledger
  [[ -n "$stub_pid" ]] && { kill "$stub_pid" 2>/dev/null; wait "$stub_pid" 2>/dev/null; }
  rm -f "$T/port"; : >"$T/log"
  env "$@" python3 "$here/mailbox_stub.py" "$T/cert.pem" "$T/key.pem" "$T/port" "$T/log" &
  stub_pid=$!
  local i; for i in $(seq 50); do [[ -s "$T/port" ]] && break; sleep 0.1; done
  [[ -s "$T/port" ]] || { echo "the stub did not start"; exit 1; }
  export MAILBOX_BOT_URL="https://127.0.0.1:$(cat "$T/port")/api"
}
# curl trusts the test certificate through its own env var; mailbox.sh is unchanged.
export CURL_CA_BUNDLE="$T/cert.pem"
# A 5dive box loads the owner's saved keys into every bash script (BASH_ENV):
# without this, mailbox.sh would use the real key instead of the fake ones.
unset BASH_ENV
live_key=sk_agent_fake
test_key=sk_agent_test_fake
printf 'Dear Jane,\nThe lease ends in March.\n' >"$T/letter.txt"
TO=(--to-name="Jane Doe" --to-line1="1 Main St" --to-city=Austin --to-state=TX --to-zip=78701)
mb() { MAILBOX_BOT_API_KEY="$1" bash "${MB:-$here/mailbox.sh}" "${@:2}"; }
posts() { jq -c 'select(.method == "POST")' "$T/log"; }
sends() { jq -c 'select(.method == "POST" and .dry_run == false)' "$T/log"; }
spent() { jq -s 'last.spent_cents // 0' "$T/log"; }

start_stub

# 0. The stub holds the contract the script must meet: no instructions version, no letter.
out=$(curl -sS -w '\n%{http_code}' -H "Authorization: Bearer $live_key" -F "document=@$T/letter.txt" \
  -F recipient_line1=x -F recipient_city=y -F recipient_state=TX -F recipient_zip=78701 \
  -F dry_run=true "$MAILBOX_BOT_URL/v1/mail")
[[ "${out##*$'\n'}" == 400 && "$(jq -r .code <<<"${out%$'\n'*}")" == MAILBOX_MD_VERSION_REQUIRED ]] \
  && ok "stub: a letter with no X-Mailbox-MD-Version gets 400 MAILBOX_MD_VERSION_REQUIRED" || bad "stub md" "$out"

# 1. Live key: the quote is the price, read from cost_cents.
start_stub
q=$(mb "$live_key" quote "$T/letter.txt" "${TO[@]}" 2>&1); rc=$?
echo "--- quote, live key:"; jq -c '{cost_cents, cost_display, estimated_live_cost_cents, test_mode, ask_the_owner, then}' <<<"$q" 2>/dev/null || echo "$q"
[[ $rc == 0 && "$(jq -r .cost_cents <<<"$q")" == 200 && "$(jq -r .test_mode <<<"$q")" == false \
   && "$(jq -r .ask_the_owner <<<"$q")" == *'Jane Doe, 1 Main St, Austin, TX 78701, starting "Dear Jane,", first class, for $2.00?' ]] \
  && ok "live quote: 200 cents, and the owner's question names who, the first line and \$2.00" || bad "live quote" "rc=$rc $q"
[[ "$(posts | jq -r '[.dry_run, .md_version, .max_cost] | @tsv')" == $'true\t3\t' && "$(spent)" == 0 ]] \
  && ok "live quote is one dry run carrying the instructions version; nothing spent" || bad "live quote dry" "$(cat "$T/log")"
live_quote=$(jq -r .cost_cents <<<"$q")

# 2. Test key: cost_cents is 0 and the live price is in estimated_live_cost_cents.
q=$(mb "$test_key" quote "$T/letter.txt" "${TO[@]}" 2>&1); rc=$?
echo "--- quote, sandbox key:"; jq -c '{cost_cents, cost_display, estimated_live_cost_cents, test_mode, ask_the_owner, then}' <<<"$q" 2>/dev/null || echo "$q"
[[ $rc == 0 && "$(jq -r .cost_cents <<<"$q")" == 0 && "$(jq -r .estimated_live_cost_cents <<<"$q")" == 200 \
   && "$(jq -r .test_mode <<<"$q")" == true && "$(jq -r .ask_the_owner <<<"$q")" == *'for $0.00 (a test letter: nothing is mailed or charged; a real one would cost $2.00)?' \
   && "$(jq -r .then <<<"$q")" == *"--max-cents=0 "* ]] \
  && ok "sandbox quote reads both price fields: 0 charged, \$2.00 live estimate, both in the owner's question" || bad "test quote" "rc=$rc $q"

# 3. No owner yes: refused before any request reaches the server.
arm_no_yes() { # arm_no_yes <script>: 0 when a send without --owner-said-yes never reaches the stub
  start_stub
  MB="$1" mb "$live_key" send "$T/letter.txt" "${TO[@]}" --max-cents="$live_quote" >"$T/out" 2>&1; local rc=$?
  [[ $rc != 0 && "$(cat "$T/out")" == *"owner"* && -z "$(posts)" && "$(spent)" == 0 ]]
}
arm_no_yes "$here/mailbox.sh" && ok "a send with no owner yes is refused; the server saw no letter, nothing spent" \
  || bad "no yes" "$(cat "$T/out") / $(cat "$T/log")"
# Mutation: the same arm against a copy with the ask removed must go red.
grep -v '(( YES )) || die' "$here/mailbox.sh" >"$T/mutant.sh"
if cmp -s "$here/mailbox.sh" "$T/mutant.sh"; then bad "mutation" "the owner-yes check line was not found to remove"
elif arm_no_yes "$T/mutant.sh"; then bad "mutation: the no-yes arm stayed green with the ask removed" "$(cat "$T/log")"
else ok "mutation: with the ask removed the no-yes arm goes red (the server got $(sends | wc -l) letter, $(spent) cents spent)"; fi

# 4. Owner said yes to the live quote: the send carries that quote as its cap.
start_stub
out=$(mb "$live_key" send "$T/letter.txt" "${TO[@]}" --max-cents="$live_quote" --owner-said-yes 2>&1); rc=$?
echo "--- send, live key, after the owner's yes:"; echo "$out" | jq -c . 2>/dev/null || echo "$out"
s=$(sends)
[[ $rc == 0 && "$(jq -r .id <<<"$out")" =~ ^[0-9a-f-]{36}$ && "$(jq -r .status <<<"$out")" == submitted \
   && "$(jq -r .cost_cents <<<"$out")" == 200 ]] \
  && ok "the send returns the letter's id and status from the documented outbound_mail wrapper" || bad "send out" "rc=$rc $out"
[[ $(wc -l <<<"$s") == 1 && "$(jq -r .max_cost <<<"$s")" == "$live_quote" && "$(jq -r .md_version <<<"$s")" == 3 \
   && "$(jq -r .idempotency_key <<<"$s")" == letter-* && "$(spent)" == 200 ]] \
  && ok "the send carries X-Max-Cost-Cents = the quote ($live_quote), the instructions version and an idempotency key" \
  || bad "send cap" "$s"
[[ "$(jq -r '.form | [.recipient_name, .recipient_line1, .recipient_city, .recipient_state, .recipient_zip, .mail_class] | @tsv' <<<"$s")" \
   == $'Jane Doe\t1 Main St\tAustin\tTX\t78701\tfirst_class' ]] \
  && ok "the recipient reaches Mailbox.bot field by field" || bad "send form" "$s"

# 5. Sandbox key: the owner's yes is to 0 cents, and the cap says 0.
start_stub
out=$(mb "$test_key" send "$T/letter.txt" "${TO[@]}" --max-cents=0 --owner-said-yes 2>&1); rc=$?
s=$(sends)
[[ $rc == 0 && "$(jq -r .test_mode <<<"$out")" == true && "$(jq -r .max_cost <<<"$s")" == 0 && "$(spent)" == 0 ]] \
  && ok "a sandbox send goes out capped at its 0-cent quote; nothing spent" || bad "test send" "rc=$rc $out $s"

# 6. The price rises between the script's re-quote and the send: Mailbox.bot's own
#    cap refuses it (422), no record, nothing spent, and the script says so.
start_stub STUB_BUMP_ON_SEND=150
out=$(mb "$live_key" send "$T/letter.txt" "${TO[@]}" --max-cents="$live_quote" --owner-said-yes 2>&1); rc=$?
echo "--- send, price rose after the yes:"; echo "$out"
[[ $rc != 0 && "$out" == *"422"*"exceeds your X-Max-Cost-Cents limit of 200"*"increase X-Max-Cost-Cents"* \
   && "$(jq -r .outcome <<<"$(sends)")" == 422 && "$(spent)" == 0 ]] \
  && ok "over the cap: the server refuses with 422, nothing spent, and the script names why" || bad "422" "rc=$rc $out $(cat "$T/log")"

# 7. A price above the owner's yes at the re-quote is refused before the send.
start_stub
out=$(mb "$live_key" send "$T/letter.txt" "${TO[@]}" --class=certified --max-cents="$live_quote" --owner-said-yes 2>&1); rc=$?
[[ $rc != 0 && "$out" == *"1200"*"ask again"* && -z "$(sends)" && "$(spent)" == 0 ]] \
  && ok "a dearer letter than the owner's yes is refused at the re-quote; no send" || bad "requote" "rc=$rc $out"

printf '\n%d passed, %d failed\n' "$pass" "$fail"
(( fail == 0 ))
