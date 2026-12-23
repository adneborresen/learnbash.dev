# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(number_answer) || fail "$given"
case $given in
  11) pass "11 people have an account. The other 26 belong to programs and to the system, and Chiara won't pay for those." ;;
  10) fail "10 is one too few. Did you count learner, and Gwen, who is on leave, and user numbers with five digits?" ;;
  37) fail "37 is the number of all accounts, and the programs are among them. Look at the user numbers." ;;
  14) fail "14 accounts have a number of 1000 or more. Some of them are above 60000: are those people?" ;;
  13) fail "13 is too many. Go by the user number only: from 1000 to 60000. A home folder in /home doesn't make a person." ;;
  12) fail "12 is too many. Go by the user number only, the third field: from 1000 to 60000. Bash as the shell or a high group number doesn't make a person." ;;
esac
fail "$given isn't right. Count the lines of /etc/passwd whose user number, the third field, is from 1000 to 60000."
