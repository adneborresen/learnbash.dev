# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/ranking.txt
unchanged sales.txt || fail "~/sales.txt has changed. Press Reset to get it back, and save the result as ~/ranking.txt."
[ -e "$file" ] || fail "There is no ~/ranking.txt yet."
[ -f "$file" ] || fail "~/ranking.txt should be a file."
[ -s "$file" ] || fail "~/ranking.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$EXPECTED/ranking.txt" && pass "All 18 products ranked: the notebook leads with 1050 sold."

other=$(grep -vxFf "$EXPECTED/ranking.txt" "$file" | head -n 1)
[ -z "$other" ] || fail "~/ranking.txt should have the complete lines of ~/sales.txt. This one is different: $other"
found=$(sort -u "$file" | grep -c .)
[ "$found" = 18 ] || fail "~/ranking.txt has $found of the 18 products."
# The first product that has sold less than the one after it.
problem=$(awk -F : 'NR > 1 && $3 + 0 > sold + 0 { print name " (" sold " sold) is listed above " $2 " (" $3 " sold)."; exit }
                    { name = $2; sold = $3 }' "$file")
[ -z "$problem" ] || fail "Not ranked by the number sold yet: $problem"
fail "The order is right, but ~/ranking.txt should have each product once, and no empty lines."
