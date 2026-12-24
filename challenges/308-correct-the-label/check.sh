# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/furniture-uk.txt
unchanged furniture.txt || fail "~/furniture.txt has changed. Press Reset to get it back, and save the result as ~/furniture-uk.txt."
[ -e "$file" ] || fail "There is no ~/furniture-uk.txt yet."
[ -f "$file" ] || fail "~/furniture-uk.txt should be a file."
[ -s "$file" ] || fail "~/furniture-uk.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$EXPECTED/furniture-uk.txt" && pass "Every colour reads Grey now, and Grayson kept its name."

cmp -s "$file" "$EXPECTED/furniture.txt" && fail "~/furniture-uk.txt is the same as the original: nothing was replaced."
lines=$(grep -c . "$file")
[ "$lines" -ge 20 ] || fail "~/furniture-uk.txt has $lines of the 20 products. Those without the word Gray belong in the copy too."
[ "$lines" = 20 ] || fail "~/furniture-uk.txt has $lines lines instead of 20."
other=$(grep -vxFf "$EXPECTED/furniture-uk.txt" "$file" | head -n 1)
case $other in
  "") ;;
  *"Gray "*) fail "Gray is still there on a line: $other" ;;
  *Greyson*) fail "The brand Grayson was changed as well: $other" ;;
  *) fail "Something else has changed on this line: $other" ;;
esac
fail "~/furniture-uk.txt should have the 20 lines in the order of the original, and nothing else."
