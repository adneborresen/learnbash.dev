# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/suppliers.txt
unchanged purchases.txt || fail "~/purchases.txt has changed. Press Reset to get it back, and save the result as ~/suppliers.txt."
[ -e "$file" ] || fail "There is no ~/suppliers.txt yet."
[ -f "$file" ] || fail "~/suppliers.txt should be a file."
[ -s "$file" ] || fail "~/suppliers.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$EXPECTED/suppliers.txt" && pass "Nine suppliers, nine letters, each name once."

grep -qE '^ *[0-9]+ +[A-Z]' "$file" && fail "~/suppliers.txt has a count in front of the names. Only the names belong on the letters."
other=$(grep -vxFf "$EXPECTED/suppliers.txt" "$file" | head -n 1)
[ -z "$other" ] || fail "~/suppliers.txt should have only the names of suppliers. This line is something else: ${other:-an empty line}"
twice=$(sort "$file" | uniq -d | head -n 1)
[ -z "$twice" ] || fail "$twice is in ~/suppliers.txt $(grep -cxF "$twice" "$file") times, so they would get more than one letter."
found=$(grep -c . "$file")
[ "$found" = 9 ] || fail "~/suppliers.txt has $found of the 9 suppliers. Missing, for example: $(grep -vxFf "$file" "$EXPECTED/suppliers.txt" | head -n 1)"
fail "Every supplier is there once. The names should be in alphabetical order, without empty lines."
