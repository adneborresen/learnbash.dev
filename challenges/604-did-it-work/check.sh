# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(number_answer) || fail "$given"
case $given in
  31) pass "31: the lid of the printer is open. Close it, and the labels will come." ;;
  0) fail "0 is the status of a command that worked. Was there another command between ./print-labels and your question? Run it again and ask right away." ;;
  12) fail "12 is the number of labels, from the text on the screen. The exit status isn't in the text: ask the shell for it." ;;
esac
fail "./print-labels ended with another number. Run it again, then ask for its exit status right away."
