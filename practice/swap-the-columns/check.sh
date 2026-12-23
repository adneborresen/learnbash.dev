# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/labels.txt
unchanged contacts.txt || fail "~/contacts.txt has changed. Press Reset to get it back, and save the result as ~/labels.txt."
[ -e "$file" ] || fail "There is no ~/labels.txt yet."
[ -f "$file" ] || fail "~/labels.txt should be a file."
[ -s "$file" ] || fail "~/labels.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$EXPECTED/labels.txt" && pass "Twenty-one people and five companies, ready for the labels."

lines=$(awk 'END { print NR }' "$file")
[ "$lines" = 26 ] || fail "~/labels.txt has $lines lines. The address book has 26."
line=$(grep -m 1 , "$file") && fail "There is still a comma in ~/labels.txt: $line"
cmp -s <(sort "$file") <(sort "$EXPECTED/labels.txt") && fail "Every name is right, but the lines are in another order than in ~/contacts.txt."
# The first line that differs, and the line of the address book it comes from.
number=$(cmp "$EXPECTED/labels.txt" "$file" 2>&1 | sed -n 's/.* line \([0-9]*\)$/\1/p')
[ -n "$number" ] || fail "~/labels.txt isn't complete. Look at its last line."
line=$(sed -n "${number}p" "$file")
from=$(sed -n "${number}p" "$LEARNER_HOME/contacts.txt")
case $from in
  *,*) fail "\"$from\" has become \"$line\"." ;;
  *) fail "\"$from\" has no comma, so it should stay as it is. It has become \"$line\"." ;;
esac
