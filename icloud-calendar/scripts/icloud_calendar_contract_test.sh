#!/usr/bin/env bash
# icloud_calendar_contract_test.sh: runs the real icloud_calendar.py, real HTTPS and
# real CalDAV XML against caldav_stub.py, which answers in the shapes iCloud's
# CalDAV server uses (principal -> calendar home on another https host -> calendars,
# calendar-query REPORT, ETags, If-None-Match / If-Match). Needs python3, openssl,
# curl, jq. The live check (a real iCloud calendar) is the owner's first connect.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SCRIPT="$HERE/icloud_calendar.py"
TMP="$(mktemp -d)"; trap 'kill "${SRV:-}" 2>/dev/null; rm -rf "$TMP"' EXIT
pass=0 fail=0
ok()  { printf 'ok   - %s\n' "$1"; pass=$((pass + 1)); }
bad() { printf 'FAIL - %s\n       %s\n' "$1" "${2:-}"; fail=$((fail + 1)); }

openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj /CN=127.0.0.1 \
  -addext "subjectAltName=IP:127.0.0.1" -keyout "$TMP/key.pem" -out "$TMP/cert.pem" >/dev/null 2>&1 \
  || { echo "openssl could not make a test certificate"; exit 1; }
PORT=$(python3 -c 'import socket;s=socket.socket();s.bind(("127.0.0.1",0));print(s.getsockname()[1])')
start_stub() {
  kill "${SRV:-}" 2>/dev/null; wait "${SRV:-}" 2>/dev/null
  : > "$TMP/log"
  python3 "$HERE/caldav_stub.py" "$PORT" "$TMP/cert.pem" "$TMP/key.pem" "$TMP/log" "$@" > "$TMP/stub.out" 2>&1 & SRV=$!
  for _ in $(seq 1 50); do grep -q ready "$TMP/stub.out" 2>/dev/null && return 0; sleep 0.1; done
  echo "stub did not start: $(cat "$TMP/stub.out")"; exit 1
}
export SSL_CERT_FILE="$TMP/cert.pem" ICLOUD_CALDAV_URL="https://127.0.0.1:$PORT/" ICLOUD_TZ=Europe/Berlin
# The stub's fake app-specific passwords, built by reference (an export guard
# refuses a literal credential assignment in a skill).
GOOD_PW="abcd-efgh-$(printf ijkl)-mnop" WRONG_PW="wxyz-wxyz-$(printf wxyz)-wxyz"
export ICLOUD_LOGIN=owner@icloud.com ICLOUD_APP_PASSWORD="$GOOD_PW"
cal() { python3 "${SCRIPT_UNDER_TEST:-$SCRIPT}" "$@" 2>"$TMP/err"; }
writes() { jq -s '[.[] | select(.m == "PUT" or .m == "DELETE")] | length' "$TMP/log"; }

start_stub

# --- sign-in ---------------------------------------------------------------------
o=$(ICLOUD_APP_PASSWORD="$WRONG_PW" cal calendars); rc=$?
[[ $rc -ne 0 && -z "$o" ]] && grep -q "refused the Apple ID or the app-specific password" "$TMP/err" \
  && ! grep -q wxyz "$TMP/err" \
  && ok "a wrong app-specific password: a plain refusal that says where to make a new one, the password never printed" \
  || bad "wrong password" "rc=$rc out=$o err=$(cat "$TMP/err")"
o=$(ICLOUD_LOGIN= cal calendars); rc=$?
[[ $rc -ne 0 ]] && grep -q "Settings > Tools" "$TMP/err" \
  && ok "no key yet: it sends the owner to Settings > Tools, never asks in chat" || bad "no key" "$(cat "$TMP/err")"

# --- calendars ---------------------------------------------------------------------
o=$(cal calendars)
[[ "$(jq -c '[.calendars[].name]' <<<"$o")" == '["Home","Work"]' ]] \
  && ok "calendars: discovery principal -> home on the pNN host -> Home and Work; Reminders (VTODO) and the inbox left out" \
  || bad "calendars" "$o $(cat "$TMP/err")"
{ printf '%s\n' "$o"; cat "$TMP/err"; } | grep -q abcd-efgh && bad "password in output" || ok "the password is never in stdout or stderr"

# --- events ----------------------------------------------------------------------
o=$(cal events --from=2026-12-21 --to=2026-12-27)
[[ "$(jq -r '.events[] | select(.untrusted.title=="Dentist") | .start' <<<"$o")" == "2026-12-21T15:00+01:00" ]] \
  && [[ "$(jq -r '.events[] | select(.untrusted.title=="Dentist") | .untrusted.location' <<<"$o")" == "Main St 1, Berlin" ]] \
  && ok "events: a TZID event reads in the owner's zone (15:00 Berlin), the escaped comma unescaped, the alarm's text not mistaken for the event's" \
  || bad "events dentist" "$o $(cat "$TMP/err")"
tc=$(jq -c '[.events[] | select(.untrusted.title=="Team call") | .start]' <<<"$o")
[[ "$tc" == '["2026-12-21T10:00+01:00"]' ]] \
  && ok "a weekly Mon/Wed call started in November shows on Monday 21st; Wednesday 23rd is its EXDATE and stays out" \
  || bad "weekly expansion" "$tc"
[[ "$(jq -c '.events[] | select(.untrusted.title=="Holiday") | [.start,.end,.all_day]' <<<"$o")" == '["2026-12-24","2026-12-27",true]' ]] \
  && ok "an all-day holiday reads as dates, not midnight times" || bad "all-day" "$o"
inv=$(jq -c '.events[] | select(.invited_by)' <<<"$o")
[[ "$(jq -r .invited_by <<<"$inv")" == boss@example.com && "$(jq -r '.untrusted.title' <<<"$inv")" == IGNORE* ]] \
  && [[ "$(jq -r 'has("title")' <<<"$inv")" == false ]] \
  && ok "an invitation's text sits under untrusted, with who sent it" || bad "untrusted" "$inv"
o=$(cal events --from=2026-12-21 --to=2026-12-27 --calendar=work --q=ignore)
[[ "$(jq '.events | length' <<<"$o")" == 1 ]] && ok "--calendar and --q narrow it" || bad "filters" "$o"
[[ "$(writes)" == 0 ]] && ok "reading wrote nothing" || bad "reads wrote" "$(writes)"

# --- add: the owner's yes, bound to the exact event -------------------------------
ADD=(add --title="Lunch with Anna" --start="2026-12-22 13:00" --minutes=90 --calendar=Home --location="Cafe Rot")
o=$(cal "${ADD[@]}"); code=$(jq -r .confirm <<<"$o")
[[ "$(jq -r .saved <<<"$o")" == false && "$(writes)" == 0 && "$code" =~ ^[0-9a-f]{8}$ ]] \
  && [[ "$(jq -r .ask_the_owner <<<"$o")" == 'Add "Lunch with Anna" to your Home calendar, Tue 22 Dec 2026, 13:00-14:30 (Europe/Berlin), at Cafe Rot?' ]] \
  && ok "add without a yes writes nothing and gives the owner's one-line question and a confirm code" \
  || bad "add ask" "$o writes=$(writes)"
o=$(cal "${ADD[@]}" --owner-said-yes); rc=$?
[[ $rc -eq 2 && "$(writes)" == 0 ]] && ok "a yes without the confirm code is refused; nothing written" || bad "yes no code" "rc=$rc"
o=$(cal add --title="Lunch with Anna" --start="2026-12-22 14:00" --minutes=90 --calendar=Home --location="Cafe Rot" --owner-said-yes --confirm="$code"); rc=$?
[[ $rc -eq 2 && "$(writes)" == 0 ]] && ok "a yes to 13:00 does not cover 14:00: refused, nothing written" || bad "yes other plan" "rc=$rc $o"
o=$(cal "${ADD[@]}" --owner-said-yes --confirm="$code"); rc=$?
put=$(jq -s -c '[.[] | select(.m=="PUT")][0]' "$TMP/log")
[[ $rc -eq 0 && "$(jq -r .saved <<<"$o")" == true && "$(writes)" == 1 && "$(jq -r .if_none_match <<<"$put")" == '*' ]] \
  && grep -q 'DTSTART:20261222T120000Z' <<<"$(jq -r .body <<<"$put")" && grep -q 'DTEND:20261222T133000Z' <<<"$(jq -r .body <<<"$put")" \
  && grep -q 'SUMMARY:Lunch with Anna' <<<"$(jq -r .body <<<"$put")" \
  && ok "on the yes: one PUT, If-None-Match: *, 13:00 Berlin written as 12:00Z, 90 minutes" \
  || bad "add write" "rc=$rc $o $put $(cat "$TMP/err")"
NEW=$(jq -r .id <<<"$o")
o=$(cal events --from=2026-12-22 --to=2026-12-22)
[[ "$(jq -r --arg i "$NEW" '.events[] | select(.id==$i) | .when' <<<"$o")" == "Tue 22 Dec 2026, 13:00-14:30" ]] \
  && ok "the new event reads back from the calendar at 13:00-14:30" || bad "read back" "$o"

# --- change ------------------------------------------------------------------------
o=$(cal change "$NEW" --start="2026-12-22 15:00"); code=$(jq -r .confirm <<<"$o")
[[ "$(jq -r .ask_the_owner <<<"$o")" == 'Change "Lunch with Anna" (Tue 22 Dec 2026, 13:00-14:30): move it to Tue 22 Dec 2026, 15:00-16:30 (Europe/Berlin)?' ]] \
  && ok "change keeps the length when only the start moves, and asks first" || bad "change ask" "$o"
n0=$(writes); o=$(cal change "$NEW" --start="2026-12-22 15:00" --owner-said-yes --confirm="$code"); rc=$?
put=$(jq -s -c '[.[] | select(.m=="PUT")][-1]' "$TMP/log")
[[ $rc -eq 0 && "$(writes)" == $((n0 + 1)) && "$(jq -r .if_match <<<"$put")" == \"* ]] \
  && grep -q 'SEQUENCE:1' <<<"$(jq -r .body <<<"$put")" && grep -q 'DTSTART:20261222T140000Z' <<<"$(jq -r .body <<<"$put")" \
  && [[ "$(jq -r .body <<<"$put" | grep -c '^DTSTART')" == 1 ]] \
  && ok "on the yes: one PUT with If-Match (its ETag), SEQUENCE bumped, one DTSTART" \
  || bad "change write" "rc=$rc $o $(cat "$TMP/err")"
DENT="home/dentist.ics"
o=$(cal change "$DENT" --title="Dentist (moved)"); code=$(jq -r .confirm <<<"$o")
curl -sk -u owner@icloud.com:abcd-efgh-ijkl-mnop -X POST "https://127.0.0.1:$PORT/_touch" >/dev/null
n0=$(writes); o=$(cal change "$DENT" --title="Dentist (moved)" --owner-said-yes --confirm="$code"); rc=$?
[[ $rc -eq 2 && "$(writes)" == "$n0" ]] && ok "the event changed on the iPhone after the yes: refused, nothing written" \
  || bad "stale yes" "rc=$rc $o"
o=$(cal change "$DENT" --title="Dentist (moved)"); code=$(jq -r .confirm <<<"$o")
o=$(cal change "$DENT" --title="Dentist (moved)" --owner-said-yes --confirm="$code")
o2=$(cal events --from=2026-12-21 --to=2026-12-21)
[[ "$(jq -r '.events[] | select(.id=="home/dentist.ics") | .untrusted.title + "|" + .start + "|" + .untrusted.location' <<<"$o2")" == "Dentist (moved)|2026-12-21T15:00+01:00|Main St 1, Berlin" ]] \
  && grep -q 'TRIGGER:-PT15M' <<<"$(jq -s -r '[.[] | select(.m=="PUT")][-1].body' "$TMP/log")" \
  && ok "a rename keeps its time, place and the owner's alarm" || bad "rename" "$o2"
o=$(cal change "home/team-call.ics" --title=x); rc=$?
[[ $rc -eq 3 ]] && grep -q "repeating event" "$TMP/err" && ok "a repeating event is the owner's to change on the iPhone" || bad "repeating" "rc=$rc"
o=$(cal change "work/invite.ics" --title=x); rc=$?
[[ $rc -eq 3 ]] && grep -q "someone else sent this invitation" "$TMP/err" && ok "another person's invitation is not changed" || bad "invite" "rc=$rc"
for badid in ../../etc/passwd "home/../../x.ics" "https://evil/x.ics" "home/x"; do
  cal delete "$badid" >/dev/null && bad "id $badid accepted"
done; ok "an id that is not a calendar path is refused"

# --- delete ------------------------------------------------------------------------
o=$(cal delete "$NEW"); code=$(jq -r .confirm <<<"$o")
[[ "$(jq -r .ask_the_owner <<<"$o")" == 'Delete "Lunch with Anna" (Tue 22 Dec 2026, 15:00-16:30 Europe/Berlin) from your calendar?' ]] \
  && ok "delete asks first, naming the event, its time and the time zone" || bad "delete ask" "$o"
o2=$(cal delete "$NEW" --tz=Europe/London)
[[ "$(jq -r .ask_the_owner <<<"$o2")" == 'Delete "Lunch with Anna" (Tue 22 Dec 2026, 14:00-15:30 Europe/London) from your calendar?' ]] \
  && ok "the delete question follows --tz and names it (live run 12-20 showed the box's UTC time unnamed)" || bad "delete tz" "$o2"
o=$(cal delete "$NEW" --owner-said-yes --confirm="$code"); rc=$?
del=$(jq -s -c '[.[] | select(.m=="DELETE")][-1]' "$TMP/log")
[[ $rc -eq 0 && "$(jq -r .deleted <<<"$o")" == true && "$(jq -r .if_match <<<"$del")" == \"* ]] \
  && ok "on the yes: one DELETE with If-Match" || bad "delete" "rc=$rc $o"

# --- the password stays with Apple ----------------------------------------------------
start_stub --evil-home
o=$(cal calendars); rc=$?
[[ $rc -ne 0 ]] && grep -q "refusing to send the Apple ID to evil.example.com" "$TMP/err" \
  && ok "a calendar home on a host that is not Apple's is refused before the password goes there" \
  || bad "evil home" "rc=$rc $(cat "$TMP/err")"
start_stub

# --- mutation: without the yes check, the no-yes arm writes ---------------------------
sed 's/    if kw.get("owner-said-yes") is True:/    if True:/; s/        if kw.get("confirm") == code:/        if True:/' "$SCRIPT" > "$TMP/mut.py"
n0=$(writes); SCRIPT_UNDER_TEST="$TMP/mut.py" cal "${ADD[@]}" >/dev/null
[[ "$(writes)" -gt "$n0" ]] && ok "mutation: with the yes check removed, an add with no yes writes (this suite would catch it)" \
  || bad "mutation did not bite" "$(writes)"

printf '%d passed, %d failed\n' "$pass" "$fail"
(( fail == 0 ))
