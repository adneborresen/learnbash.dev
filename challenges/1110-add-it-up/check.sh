# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
ANSWER=${ANSWER//[ ,]/} # 9,202 is fine too
given=$(number_answer) || fail "$given"
case $given in
  9202) pass "9202 parcels. That's not quite enough for the discount, and now Ifeoma knows it before she calls." ;;
  11228) fail "11228 is too much, by exactly 2026. Look for that number in the file: it isn't a number of parcels." ;;
  10499) fail "10499 is the total of the wrong year, and the 2025 from the header line was added as well." ;;
  8474) fail "8474 parcels were sent in 2025. The numbers for 2026 are in the last field." ;;
  9128) fail "9128 is 74 too few: that is the number for Australia, the first country. Only the header line has to be left out." ;;
  41) fail "41 is only the number for the last country. Each value has to be added to those before it." ;;
  74) fail "74 is only the number for the first country. Add up all of them." ;;
  1604) fail "1604 is the largest single number. Add up all countries." ;;
  36 | 37) fail "$given is a number of lines. Add up the values in the last field." ;;
  17676 | 21727) fail "$given has the numbers for both years in it. Only those for 2026 count." ;;
  0) fail "The total isn't 0. Does awk know that the fields end at a ; ?" ;;
esac
fail "$given isn't the total for 2026. Add up the third field of every country, and nothing else."
