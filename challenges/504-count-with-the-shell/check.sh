# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
case ${given//[[:space:]]/} in
  -192) fail "Minus 192 mugs can't be right. Without brackets, Bash multiplies 29 * 24 first. Put brackets around the boxes." ;;
  *[0-9][-+*/x]* | *[*\(\)]*) fail "That is the calculation as text. Between \$(( and )) Bash works it out." ;;
esac
given=$(number_answer) || fail "$given"
[ "$given" = 11400 ] && pass "11400 mugs: 475 good boxes with 24 mugs each."
case $given in
  12096) fail "12096 is every mug on the truck. The damaged boxes still have to come off." ;;
  475) fail "475 is the number of good boxes. How many mugs are in them?" ;;
  504) fail "504 is the number of all boxes. Take off the damaged ones, then count the mugs." ;;
  12067) fail "That takes away 29 mugs. The note says 29 boxes are damaged, and each holds 24 mugs." ;;
esac
fail "Not quite. Start with the good boxes: pallets times boxes per pallet, minus the damaged ones."
