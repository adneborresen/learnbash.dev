# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the total into the answer box first."
# "19,168.88 EUR", "19 168.88" and "19168,88" mean the same number.
given=${given//[!0-9.,+-]/}
[[ $given =~ ^(.*),([0-9]{1,2})$ ]] && given=${BASH_REMATCH[1]//./}.${BASH_REMATCH[2]}
given=${given//,/}
given=${given#+}
case $given in
  19168.88) pass "19168.88 in total, refunds included." ;;
  19168.9 | 19168.90) fail "Very close, but this is rounded: awk's print shows only six digits. Enter the total with both decimals." ;;
  19168 | 19169) fail "Very close, but this is rounded. Enter the total with two decimals." ;;
  20286.81) fail "That is the total of the payments without the refunds. The negative amounts belong to it, too." ;;
  21404.74) fail "Negative amounts are refunds. They should make the total smaller, not larger." ;;
esac
[[ $given =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || fail "Enter just the total, as a number with two decimals."
fail "$given isn't the total of the amounts. Do you add up the fourth column of every line?"
