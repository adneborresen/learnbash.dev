# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/codes-upper.txt
unchanged codes.txt || fail "~/codes.txt has changed. Press Reset to get it back, and save the result as ~/codes-upper.txt."
[ -e "$file" ] || fail "There is no ~/codes-upper.txt yet."
[ -f "$file" ] || fail "~/codes-upper.txt should be a file."
[ -s "$file" ] || fail "~/codes-upper.txt is empty. If tr complained about an extra operand: it takes no file name, send it the text through a pipe."
same_text "$file" "$EXPECTED/codes-upper.txt" && pass "20 codes, all in capitals. The till will know them."

lines=$(grep -c . "$file")
[ "$lines" = 20 ] || fail "There are 20 codes, one per line. The number of lines in ~/codes-upper.txt is $lines."
small=$(grep -m 1 '[a-z]' "$file") && fail "There are still small letters in ~/codes-upper.txt, for example in $small."
# The first code that differs, next to what it was.
{ cat "$file"; echo; } > /run/learnbash/got.txt
while IFS= read -r had <&3 && IFS= read -r want <&4 && IFS= read -r got <&5; do
  [ "$got" = "$want" ] || fail "$had should become $want, but ~/codes-upper.txt has: ${got:-an empty line}"
done 3< "$LEARNER_HOME/codes.txt" 4< "$EXPECTED/codes-upper.txt" 5< /run/learnbash/got.txt
fail "The codes are right, but ~/codes-upper.txt should have nothing else in it, not even empty lines."
