# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script write-invoices.sh executable

# Three runs in one: stopped by TERM in the second of three invoices, stopped by INT in the first one,
# and left alone. The pauses take no time here. One of them sends the signal to the script.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf orders invoices; mkdir orders invoices .TERM .INT
  for n in 71 72 73; do printf "customer: C%s\nitem: lamp\nprice: %s.00\n" $n $n > orders/$n.txt; done
  sleep() {
    echo >> ~/.pauses
    mapfile -t pauses < ~/.pauses
    case $SEND-${#pauses[@]} in TERM-3 | INT-1) kill -$SEND $$ ;; esac
  }
  export -f sleep
  for signal in TERM INT; do
    SEND=$signal ./write-invoices.sh > .$signal/out 2> .$signal/err; echo $? > .$signal/status
    mv invoices/* .$signal; mv .pauses .$signal/pauses
  done 2> /dev/null
  rm orders/73.txt
  export SEND=' seconds=20 run_script write-invoices.sh

# complete FOLDER NUMBER: the invoice is there, with all its lines.
complete() {
  local text
  [ -f "$sandbox/$1/$2.txt" ] || return 1
  text=$(<"$sandbox/$1/$2.txt")
  [[ $text == *"order $2"*"customer: C$2"*"item: lamp"*"price: $2.00"*"Thank you"* ]]
}
err=${err%%$'\n'*}
for number in 71 72; do
  complete invoices "$number" || fail "When nobody stops the script, one of the invoices isn't complete.${err:+ Bash says: ${err#*write-invoices.sh: }} Press Reset if you need the old script back."
done
[[ $out == *"All invoices are written."* ]] || fail "When nobody stops the script, it should still say at the end: All invoices are written."
[ "$status" = 0 ] || fail "When nobody stops the script, it should end with status 0. It ended with $status."
# Without them, the signals below would have come at another moment, or not at all.
pauses=()
[ ! -e "$sandbox/.pauses" ] || mapfile -t pauses < "$sandbox/.pauses"
[ ${#pauses[@]} = 4 ] || fail "There should be two pauses in every invoice, sleep 1, as before. Press Reset if you need the old script back."

for signal in TERM INT; do
  case $signal in
    TERM) now=72 next=73 how="After kill (TERM) in the middle of an invoice" ;;
    INT) now=71 next=72 how="With kill (TERM) it works. But after Ctrl+C (INT) in the middle of an invoice" ;;
  esac
  said=$(<"$sandbox/.$signal/out")$'\n'$(<"$sandbox/.$signal/err") status=$(<"$sandbox/.$signal/status")
  if ! complete ".$signal" "$now"; then
    [ -f "$sandbox/.$signal/$now.txt" ] || fail "$how, that invoice is gone. The script should finish it."
    fail "$how, the script ends at once, and that invoice stays half written."
  fi
  [ ! -e "$sandbox/.$signal/$next.txt" ] || fail "$how, the script finishes that invoice, but then goes on with the next one."
  [[ $said == *"Stopped after order $now."* ]] || fail "$how, the script finishes and stops. But it doesn't say: Stopped after order $now."
  [[ $said != *"All invoices are written."* ]] || fail "$how, the script stops, but it still claims: All invoices are written."
  [ "$status" != 0 ] || fail "$how, the script stops, but with status 0, as if all invoices were written. It should be 1."
  [ "$status" = 1 ] || fail "$how, the script should end with status 1. It ended with $status."
done
pass "However somebody stops it, there are no half invoices any more."
