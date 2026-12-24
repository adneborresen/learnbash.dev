# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(number_answer) || fail "$given"
case $given in
  36) pass "36 messages: 20 sent and 16 refused. Now Mateo can write to them." ;;
  20) fail "20 is the number of messages that were sent. The refused ones for post.example are missing: they went around the pipe." ;;
  16) fail "16 is the number of messages that were refused. The ones that were sent count as well." ;;
  24) fail "24 is the number of refused messages for all providers. Count only post.example, but sent and refused." ;;
  44) fail "44 includes refused messages of other providers. They were on the screen, but nothing had searched them yet." ;;
  120) fail "120 is the number of all messages. Count only the lines about post.example." ;;
esac
fail "$given isn't the number of lines about post.example. Count the sent and the refused ones together."
