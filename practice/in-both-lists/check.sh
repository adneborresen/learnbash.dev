# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/both.txt wanted=$EXPECTED/both.txt
unchanged newsletter.txt orders.txt || fail "One of the two lists has changed. Press Reset to get them back, and save the result as ~/both.txt."
[ -e "$file" ] || fail "There is no ~/both.txt yet."
[ -f "$file" ] || fail "~/both.txt should be a file."
[ -s "$file" ] || fail "~/both.txt is empty. Was there an error message in the terminal?"
sort "$file" > /run/learnbash/sorted
cmp -s /run/learnbash/sorted "$wanted" && pass "Eight people read the newsletter and ordered in December."

grep -q $'\t' "$file" && fail "The names in ~/both.txt are in several columns. Only the people who are in both lists belong there."
grep -qE '^[[:space:]]*$' "$file" && fail "~/both.txt has an empty line. It should contain only names."
other=$(grep -vxFf "$wanted" "$file" | head -n 1)
if [ -n "$other" ]; then
  name=$(sed 's/^[[:space:]]*//; s/[[:space:]]*$//' <<<"$other")
  [ "$name" = "$other" ] || fail "There are spaces around a name in ~/both.txt: \"$other\""
  grep -qxF -- "$name" "$LEARNER_HOME/newsletter.txt" && fail "$name gets the newsletter, but has no order in December."
  grep -qxF -- "$name" "$LEARNER_HOME/orders.txt" && fail "$name has ordered something, but isn't in the newsletter list under exactly this name."
  fail "~/both.txt should have only names from the lists. This line is something else: $other"
fi
found=$(sort -u "$file" | grep -c .)
[ "$found" = 8 ] || fail "~/both.txt has $found of the 8 people. Missing, for example: $(grep -vxFf "$file" "$wanted" | head -n 1)"
fail "All eight people are there, but $(uniq -d /run/learnbash/sorted | head -n 1) more than once. Each name should be there once."
