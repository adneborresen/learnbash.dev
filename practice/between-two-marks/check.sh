# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/drafts.txt expected=$EXPECTED/drafts.txt
unchanged export.log || fail "~/export.log has changed. Press Reset to get it back, and save the result as ~/drafts.txt."
[ -e "$file" ] || fail "There is no ~/drafts.txt yet."
[ -f "$file" ] || fail "~/drafts.txt should be a file."
[ -s "$file" ] || fail "~/drafts.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$expected" && pass "Three drafts, complete, without the marks and the messages."

mark=$(grep -m 1 -xE 'BEGIN|END' "$file") && fail "The mark $mark is still in ~/drafts.txt. Only the lines between the marks should be there."
other=$(grep -vxFf "$expected" "$file" | head -n 1)
[ -z "$other" ] || fail "This line isn't part of the text of a draft, or it has changed: $other"
missing=$(grep -vxFf "$file" "$expected" | head -n 1)
[ -z "$missing" ] || fail "~/drafts.txt has $(grep -c '' "$file") of the 17 lines. This one is missing, for example: $missing"
fail "All the text is there, but it should have the same 17 lines in the same order as in ~/export.log, blank lines included. ~/drafts.txt has $(grep -c '' "$file")."
