# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/stock.txt
unchanged stock-count.txt || fail "~/stock-count.txt has changed. Press Reset to get it back, and save the result as ~/stock.txt."
[ -e "$file" ] || fail "There is no ~/stock.txt yet."
[ -f "$file" ] || fail "~/stock.txt should be a file."
[ -s "$file" ] || fail "~/stock.txt is empty."
same_text "$file" "$EXPECTED/stock.txt" && pass "21 products, no remarks, and the names with a # are still there."

grep -q '^[^#]' "$file" || fail "~/stock.txt has only the remarks. The products are the part to keep."
remark=$(grep -m 1 '^#' "$file") && fail "~/stock.txt still has a remark in it: $remark"
found=$(sort -u "$file" | grep -cxFf "$EXPECTED/stock.txt")
if [ "$found" -lt 21 ]; then
  missing=$(grep -vxFf "$file" "$EXPECTED/stock.txt" | head -n 1)
  fail "~/stock.txt has $found of the 21 products. One that is missing: $missing"
fi
fail "All products are there, but ~/stock.txt should have each line once, in the order of the count, and nothing else."
