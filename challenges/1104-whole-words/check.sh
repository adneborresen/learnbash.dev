# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(number_answer) || fail "$given"
case $given in
  14) pass "14 calls in five days. Noura picks up the phone at once." ;;
  36 | 37 | 39) fail "$given includes lines with longer words, such as Lisbon and Linen. Only the word Li by itself counts." ;;
  23 | 40) fail "$given isn't the number of lines with the word Li. Longer words, such as Lisbon and Linen, don't count." ;;
  7) fail "7 lines have a space on both sides of the name. In the others there is a comma, a full stop or something else next to it." ;;
  13) fail "13 is one too few. On one line, the name is the very last thing." ;;
  15) fail "15 is how often the name appears. On one line it's there twice, and that was one call." ;;
  10) fail "10 lines have the text \"Ms Li\". One of them is about Ms Lindqvist, and other lines have the name without \"Ms\"." ;;
  9) fail "9 lines have \"Ms\" in front of the name. On the others it's there without it." ;;
  60) fail "60 is the number of all calls. Count only those with the name Li." ;;
esac
fail "$given isn't the number of lines with the word Li. Read the lines your search finds."
