# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
{ cmp -s /srv/web01/index.html "$EXPECTED/old.html" && cmp -s /srv/web02/index.html "$EXPECTED/new.html"; } ||
  fail "The pages on the servers have changed. Press Reset to get them back: the servers themselves are fine."

page=/run/learnbash/page
rm -f "$page"
as_learner curl -s -m 5 http://shop.test/ > "$page"
address=$(getent hosts shop.test | awk 'NR == 1 { print $1 }')
cmp -s "$page" "$EXPECTED/old.html" && fail "http://shop.test/ still shows the old shop: this machine takes $address for its address."
if ! cmp -s "$page" "$EXPECTED/new.html"; then
  [ -n "$address" ] || fail "http://shop.test/ doesn't answer: this machine knows no address for shop.test any more."
  fail "http://shop.test/ doesn't show the new shop: this machine takes $address for its address."
fi

# Every other name still leads where it led before.
for server in "127.0.0.1 localhost" "127.0.0.11 web01" "127.0.0.12 web02" "127.0.0.21 db01" "127.0.0.22 backup01"; do
  address=${server% *} name=${server#* }
  awk -v address="$address" -v name="$name" '
    { sub(/#.*/, "") }
    { for (i = 2; i <= NF; i++) if ($i == name) { found = 1; exit $1 != address } }
    END { if (!found) exit 1 }' /etc/hosts || fail "http://shop.test/ shows the new shop, but this machine no longer knows that $name is $address."
done
pass "shop.test leads to the new shop, and every other name to where it led before."
