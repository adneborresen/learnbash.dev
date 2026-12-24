# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the code of the error into the answer box first."
given=${given^^}
[[ $given =~ E[0-9]+ ]] && given=${BASH_REMATCH[0]}
case $given in
  E17 | 17) pass "E17, no light from the laser. Ngozi wipes the window of the scanner with her sleeve, and the parcel goes through." ;;
  E31 | 31) fail "E31 was the error of gate 4 with the old battery. Look at the time in front of it. What does gate 4 say now?" ;;
  E08 | 8 | 08) fail "E08 comes from other gates. Ngozi is standing at gate 4." ;;
  E00) fail "E00 was only an example of what a code looks like. Look for the next error of gate 4 in the log." ;;
esac
fail "Gate 4 hasn't reported an error with that code. Enter the code after the word ERROR, such as E00."
