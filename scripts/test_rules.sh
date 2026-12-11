#!/usr/bin/env bash
# Checks the package's rules against fixtures and its own docs. Needs vale and jq.
set -euo pipefail
cd "$(dirname "$0")/.."
command -v vale >/dev/null || { echo "vale not installed (brew install vale)"; exit 1; }
command -v jq >/dev/null || { echo "jq not installed (brew install jq)"; exit 1; }
fail() { echo "FAIL: $*"; exit 1; }
# CI installs the version in rules.yml; another local version can pass what CI fails.
want="$(sed -n 's|.*releases/download/v\([0-9.]*\)/.*|\1|p' .github/workflows/rules.yml)"
have="$(vale --version | sed 's/^vale version //')"
[ -n "$want" ] || fail "no Vale version found in .github/workflows/rules.yml"
[ "$have" = "$want" ] || fail "local Vale is $have, but rules.yml installs $want"

# Fixtures hold @@EMDASH@@ so the repository itself never contains U+2014.
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
cp -R HouseStyle .vale.ini "$work/"
# Consumers run vale sync, which installs a grammar per code file type; without one, Vale reads .py comments differently.
(cd "$work" && vale sync >/dev/null) || fail "vale sync could not install the grammars"
mkdir "$work/tests"
for f in tests/*; do
  sed $'s/@@EMDASH@@/\xe2\x80\x94/g' "$f" > "$work/$f"
done

run() { (cd "$work" && vale --minAlertLevel=error --output=JSON "$1" || true); }
count() { echo "$1" | jq --arg c "$2" '[.[][] | select(.Check==$c)] | length'; }
has() { echo "$1" | jq -e --arg w "$2" '[.[][] | select(.Check=="HouseStyle.Promotional" and (.Match|ascii_downcase)==$w)] | length >= 1' >/dev/null; }

echo "0. every rule has a message, meta.json is valid..."
for f in HouseStyle/*.yml; do
  grep -q '^message:' "$f" || fail "$f has no message: line"
done
jq -e 'has("feed") and has("vale_version")' HouseStyle/meta.json >/dev/null || fail "HouseStyle/meta.json must parse and have feed and vale_version"

echo "1. should-alert.md raises every expected check..."
out="$(run tests/should-alert.md)"
for want in seamless seamlessly cutting-edge "cutting edge" game-changer game-changers "game changer" "game changers" game-changing \
  revolutionary revolutionize revolutionizes revolutionise revolutionised revolutionizing groundbreaking ground-breaking \
  unleash unleashes unleashed unleashing world-class "world class" state-of-the-art "state of the art" blazing blazingly \
  "robust solution" "robust solutions" best-in-class "best in class"; do
  has "$out" "$want" || fail "expected Promotional alert for '$want'"
done
[ "$(count "$out" HouseStyle.Dashes)" = "2" ] || fail "expected two Dashes alerts (prose and code span)"

echo "1b. Filler tokens raise HouseStyle.Filler..."
for want in "delve" "delves" "delved" "delving" "testament to" "testaments to" "rich tapestry" "beacon of" "beacons of" "nestled"; do
  echo "$out" | jq -e --arg w "$want" '[.[][] | select(.Check=="HouseStyle.Filler" and (.Match|ascii_downcase)==$w)] | length >= 1' >/dev/null \
    || fail "expected Filler alert for '$want'"
done

echo "1c. Title Case headings raise HouseStyle.Headings..."
lines="$(echo "$out" | jq -c '[.[][] | select(.Check=="HouseStyle.Headings") | .Line]')"
[ "$lines" = "[16,18,20,22,24,26,28,30,32,34,36,38,40,42,44,46,48,50,52,54,56,58,60,62]" ] || fail "Headings alerts on wrong lines: $lines"

echo "2. should-pass.md raises no alerts..."
out="$(run tests/should-pass.md)"
[ "$(echo "$out" | jq 'length')" = "0" ] || fail "unexpected alerts: $(echo "$out" | jq -c '[.[][] | {Line,Match}]')"

echo "3. ShouldAlert.swift flags the dash in a string and in a comment, promo only in comments..."
out="$(run tests/ShouldAlert.swift)"
[ "$(count "$out" HouseStyle.Dashes)" = "2" ] || fail "expected two Dashes alerts in Swift (string and comment)"
has "$out" seamless || fail "expected Promotional alert for 'seamless' in a comment"
echo "$out" | jq -e '[.[][] | select(.Check=="HouseStyle.Filler" and (.Match|ascii_downcase)=="delve")] | length == 1' >/dev/null \
  || fail "expected one Filler alert for 'delve' in a Swift comment only"

echo "4. ShouldPass.swift raises no alerts..."
out="$(run tests/ShouldPass.swift)"
[ "$(echo "$out" | jq 'length')" = "0" ] || fail "unexpected alerts: $(echo "$out" | jq -c '[.[][] | {Line,Match}]')"

echo "4c. .txt and .py: the word rules and Dashes, never Headings; in .py the word rules read # comments and docstrings, not strings or code..."
out="$(run tests/should-alert.txt)"
[ "$(echo "$out" | jq -c '[.[][] | .Check] | sort')" = '["HouseStyle.Dashes","HouseStyle.Filler","HouseStyle.Promotional"]' ] \
  || fail "should-alert.txt: unexpected checks: $(echo "$out" | jq -c '[.[][] | {Line,Check}]')"
out="$(run tests/should-alert.py)"
[ "$(echo "$out" | jq -c '[.[][] | "\(.Line) \(.Check)"] | sort')" = '["11 HouseStyle.Promotional","12 HouseStyle.Filler","2 HouseStyle.Dashes","2 HouseStyle.Promotional","5 HouseStyle.Dashes","5 HouseStyle.Promotional","6 HouseStyle.Filler","7 HouseStyle.Dashes"]' ] \
  || fail "should-alert.py: unexpected checks: $(echo "$out" | jq -c '[.[][] | {Line,Check}]')"
for f in tests/should-pass.txt tests/should-pass.py; do
  out="$(run "$f")"
  [ "$(echo "$out" | jq 'length')" = "0" ] || fail "$f: unexpected alerts: $(echo "$out" | jq -c '[.[][] | {Line,Match}]')"
done

echo "4d. web file types turn on Dashes alone..."
for spec in ts:2 js:2 svelte:3 css:2 html:3 json:2 sql:2; do
  ext="${spec%:*}" want_dashes="${spec#*:}"
  out="$(run "tests/should-alert.$ext")"
  [ "$(count "$out" HouseStyle.Dashes)" = "$want_dashes" ] || fail "should-alert.$ext: expected $want_dashes Dashes alerts, got $(count "$out" HouseStyle.Dashes)"
  [ "$(echo "$out" | jq '[.[][]] | length')" = "$want_dashes" ] || fail "should-alert.$ext: a rule other than Dashes alerted"
  out="$(run "tests/should-pass.$ext")"
  [ "$(echo "$out" | jq 'length')" = "0" ] || fail "should-pass.$ext: unexpected alerts: $(echo "$out" | jq -c '[.[][] | {Line,Check}]')"
done

echo "4b. the repository's own docs raise no alerts (tests/ is excluded: its fixtures are meant to alert)..."
docs=()
while IFS= read -r f; do
  case "$f" in tests/*|docs/private/*) ;; *) [ -f "$f" ] && docs+=("$f") ;; esac
done < <(git ls-files '*.md')
out="$(vale --minAlertLevel=error --output=JSON "${docs[@]}" || true)"
[ "$(echo "$out" | jq 'length')" = "0" ] || fail "alerts in own docs: $(echo "$out" | jq -c '[to_entries[] | .key as $f | .value[] | {File:$f,Line,Match}]')"

echo "5. no em dashes in the repository..."
status=0
hits="$(git grep --untracked -lI $'\xe2\x80\x94')" || status=$?
case "$status" in
  0) fail "em dash (U+2014) found in: $hits" ;;
  1) ;;
  *) fail "git grep failed with status $status" ;;
esac

echo "OK"
