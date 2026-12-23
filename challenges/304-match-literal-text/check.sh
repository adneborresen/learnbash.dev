# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(number_answer) || fail "$given"
case $given in
  17) pass "17 orders for PA-1.5, and no other model among them." ;;
  49) fail "49 includes other models. Look at the lines you counted: is PA-1.5 on every one of them?" ;;
  160) fail "160 is the number of all orders. Count only those for the model PA-1.5." ;;
  0) fail "There are orders for PA-1.5. Did you type the model exactly, with a capital P and A?" ;;
esac
fail "$given is not the number of lines with exactly the text PA-1.5."
