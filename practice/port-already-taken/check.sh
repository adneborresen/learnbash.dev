# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
page=/run/learnbash/page
{ curl -s -m 5 -o "$page" http://localhost:8081/ && cmp -s "$page" "$EXPECTED/warehouse/index.html"; } ||
  fail "The warehouse page at http://localhost:8081/ doesn't answer any more. That server had nothing to do with it: press Reset, and stop only the one that is in the way."

curl -s -m 5 -o "$page" http://localhost:8080/ || {
  as_learner bin/shop status > /dev/null && fail "The shop is running, but nothing answers at http://localhost:8080/."
  fail "Nothing answers at http://localhost:8080/ now. The port is free, so the shop can be started."
}
grep -q November "$page" && fail "http://localhost:8080/ still shows November's prices."
cmp -s "$page" "$EXPECTED/shop/december/index.html" || fail "http://localhost:8080/ answers, but not with the page from ~/shop/december."
as_learner bin/shop status > /dev/null || fail "http://localhost:8080/ shows December's prices, but ~/bin/shop status says that the shop isn't running."
pass "December is online, and the warehouse didn't notice a thing."
