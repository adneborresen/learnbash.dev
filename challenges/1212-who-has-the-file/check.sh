# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the name of the program or its process ID into the answer box first."
# A whole line of lsof or pgrep -a is fine, too: the first number in it is the process ID.
read -ra words <<< "$given"
for word in "${words[@]}"; do
  [[ ! $word =~ ^[0-9]+$ ]] || { given=$word; break; }
done
if [[ $given =~ ^[0-9]+$ ]]; then
  number=$given
  { read -r given < "/proc/$number/comm"; } 2> /dev/null || fail "There is no process $number now."
fi
case ${given##*/} in
  till-demo) pass "The till for practice writes into the real orders. Now somebody can give it a file of its own." ;;
  order-import*) fail "order-import has the file name in its command line. But it closed the file at six o'clock. Who has it open now?" ;;
  tail) fail "tail has the file open, but only for reading. Somebody watches the orders with it. Who is writing?" ;;
  till-main) fail "till-main writes into another file, /srv/shop/orders-by-phone.csv. Who has /srv/shop/orders.csv open?" ;;
  orders.csv | TEST*) fail "That is what is written, or where. The question is which program writes it." ;;
esac
fail "\"$given\" doesn't have /srv/shop/orders.csv open for writing. Enter the name or the process ID of the program that has."
