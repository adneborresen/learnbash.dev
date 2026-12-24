# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(number_answer) || fail "$given"
[ "$given" = 1014 ] && pass "1014 is the one. All the others from 987 to 1043 are there."
line=$(grep -m 1 "^$given;" "$LEARNER_HOME/invoices.txt") && fail "Invoice $given is there: $line"
[ "$given" -gt 1043 ] && fail "$given is larger than every number in the list. The missing one lies between the smallest and the largest."
fail "$given is smaller than every number in the list. The missing one lies between the smallest and the largest."
