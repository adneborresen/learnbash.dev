# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/sold-out.txt wanted=$EXPECTED/sold-out.txt
unchanged website.txt warehouse.txt || fail "One of the two lists has changed. Press Reset to get them back, and save the result as ~/sold-out.txt."
[ -e "$file" ] || fail "There is no ~/sold-out.txt yet."
[ -f "$file" ] || fail "~/sold-out.txt should be a file."
[ -s "$file" ] || fail "~/sold-out.txt is empty. Was there an error message in the terminal?"
sort "$file" > /run/learnbash/sorted
cmp -s /run/learnbash/sorted "$wanted" && pass "Six products to take off the website, or to order again."

grep -qE '^[[:space:]]*$' "$file" && fail "~/sold-out.txt has an empty line. It should contain only product codes."
other=$(grep -vxFf "$wanted" "$file" | head -n 1)
if [ -n "$other" ]; then
  if grep -qxF -- "$other" "$EXPECTED/warehouse.txt"; then
    grep -qxF -- "$other" "$EXPECTED/website.txt" || fail "$other is in the warehouse, but not on the website. It should be the other way round."
    fail "$other is in both lists, so it isn't sold out."
  fi
  fail "~/sold-out.txt should have only product codes. This line has something else in it: \"$other\""
fi
found=$(sort -u "$file" | grep -c .)
[ "$found" = 6 ] || fail "~/sold-out.txt has $found of the 6 codes. Missing, for example: $(grep -vxFf "$file" "$wanted" | head -n 1)"
fail "All six codes are there, but $(uniq -d /run/learnbash/sorted | head -n 1) more than once."
