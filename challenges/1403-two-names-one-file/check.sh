# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the name of the file into the answer box first."
[[ $given != *[[:space:]]* ]] || fail "Enter only the name of one file, without the rest of the line."
name=${given##*/}
case $name in
  delay.txt) pass "delay.txt: whatever Deeqa typed into her draft, every customer with a late parcel would have got it." ;;
  delay) fail "Enter the whole name, with its ending." ;;
  exchange.txt | return.txt) fail "$name does have two names. But the other one is $([ "$name" = return.txt ] && echo exchange.txt || echo return.txt), not Deeqa's draft: its number is a different one." ;;
  complaint.txt | refund.txt) fail "$name has the same text as the draft, but it is a file of its own: a copy." ;;
  shipped.txt | birthday.txt) fail "$name doesn't even have the same text as the draft." ;;
  reply.txt) fail "reply.txt is Deeqa's draft itself. Enter its second name, the one in ~/templates." ;;
  notes.txt | second-name.txt) fail "That was only for trying it out. Enter the name of a file in ~/templates." ;;
esac
[[ $name =~ ^[0-9]+$ ]] && fail "Enter the name of the file, not its number."
fail "There is no template with the name $name. Enter the name of a file in ~/templates."
