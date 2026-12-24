# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/count-short.txt wanted=$EXPECTED/count-short.txt
unchanged count.txt || fail "~/count.txt has changed. Press Reset to get it back, and save the result as ~/count-short.txt."
[ -e "$file" ] || fail "There is no ~/count-short.txt yet."
[ -f "$file" ] || fail "~/count-short.txt should be a file."
[ -s "$file" ] || fail "~/count-short.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$wanted" && pass "Compact, and every line of the count is still there."

number=$(grep -n -m 1 '^$' "$file") && fail "Line ${number%%:*} of ~/count-short.txt is still empty."
number=$(grep -n -m 1 '^[[:space:]]*$' "$file") && fail "Line ${number%%:*} of ~/count-short.txt looks empty, but it contains spaces. Such lines should go too."
# What is gone, ignoring the spaces? Then: which line looks different?
squeezed() { tr -s ' ' < "$1" | sed 's/^ //; s/ $//' | sort; }
missing=$(comm -23 <(squeezed "$wanted") <(squeezed "$file") 2> /dev/null | head -n 1)
[ -z "$missing" ] || fail "This line is missing or changed: $missing"
other=$(grep -vxFf "$wanted" "$file" | head -n 1)
[ -z "$other" ] || fail "This line isn't exactly as it was, look at its spaces: \"$other\""
fail "All the lines are there, but not in the same order and number as in ~/count.txt."
