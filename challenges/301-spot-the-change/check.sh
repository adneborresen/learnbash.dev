# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the price into the answer box first."
case $given in *[0-9]*[[:space:]]*[0-9]*) fail "Enter just one price, for example 12.50." ;; esac
# A currency and a decimal comma are fine: "€ 43,50", "43.5 EUR".
price=${given//,/.}
price=${price//€/}
price=${price//EUR/}
price=${price//[[:space:]]/}
case $price in
  43.50 | 43.5) pass "43.50: the white desk lamp went up from 34.50. Two digits were swapped." ;;
  34.50 | 34.5) fail "34.50 is the price in March. Which side of the comparison is April?" ;;
  18.90 | 18.9) fail "18.90 belongs to the new product. The other difference is the changed price." ;;
  9.00 | 9) fail "That is the difference. Enter the price that is in April's list." ;;
  *[!0-9.]*) fail "Enter just the price, for example 12.50." ;;
esac
fail "$price is not the price that changed. Look for a line that is different in the two lists."
