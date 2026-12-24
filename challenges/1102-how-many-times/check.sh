# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/cards.txt wanted=$EXPECTED/cards.txt
unchanged typed.txt || fail "~/typed.txt has changed. Press Reset to get it back, and save the card numbers as ~/cards.txt."
[ -e "$file" ] || fail "There is no ~/cards.txt yet."
[ -f "$file" ] || fail "~/cards.txt should be a file."
[ -s "$file" ] || fail "~/cards.txt is empty: no line fitted the pattern. The signs + ? and { } only have a special meaning with grep -E."
same_text "$file" "$wanted" && pass "$(grep -c . "$wanted") lines with a correct card number. Those customers did have a problem, and Jelena will look into it."

other=$(grep -vxFf "$wanted" "$file" | head -n 1)
if [ -n "$other" ]; then
  grep -qxFe "$other" "$LEARNER_HOME/typed.txt" || fail "~/cards.txt should have complete lines of ~/typed.txt. This one is different: $other"
  only="A line in ~/cards.txt isn't a card number: $other "
  [[ $other =~ ^[A-Z]+-?([0-9]+)$ ]] && fail "$only It has ${#BASH_REMATCH[1]} digits instead of six."
  [[ $other =~ ^-?[0-9]+$ ]] && fail "$only There is no letter in front of the number."
  [[ $other =~ ^[A-Z]+--+[0-9]+$ ]] && fail "$only It has more than one dash."
  [[ $other =~ [A-Z]+-?[0-9]{6} ]] && fail "$only There is something else on the line as well."
  [[ $other =~ ^[A-Za-z]+-[0-9]{6}$ ]] && fail "$only The branch isn't in capital letters."
  fail "$only"
fi
found=$(sort -u "$file" | grep -c .) total=$(sort -u "$wanted" | grep -c .)
if [ "$found" != "$total" ]; then
  other=$(grep -vxFf "$file" "$wanted" | head -n 1)
  why=""
  [[ $other =~ [A-Z][0-9] ]] && why=" The dash may be missing."
  [[ $other == X-* ]] && why=" One letter is enough."
  fail "All lines in ~/cards.txt are card numbers, but some are missing, for example $other.$why"
fi
fail "~/cards.txt should have the card numbers in the order of ~/typed.txt, LYON-204518 twice, and no empty lines."
