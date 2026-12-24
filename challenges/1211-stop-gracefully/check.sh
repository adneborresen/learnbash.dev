# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script write-invoices.sh executable

# Three runs in one: stopped by TERM in the first of two invoices, the same with INT, and left alone with
# a single order. The pauses take no time here. One of them sends the signal to the script.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf orders invoices; mkdir orders invoices .TERM .INT
  for n in 71 72; do printf "customer: C%s\nitem: lamp\nprice: %s.00\n" $n $n > orders/$n.txt; done
  sleep() {
    echo >> ~/.pauses
    mapfile -t pauses < ~/.pauses
    case $SEND-${#pauses[@]} in TERM-2 | INT-1) kill -$SEND $$ ;; esac
  }
  export -f sleep
  for signal in TERM INT; do
    SEND=$signal ./write-invoices.sh > .$signal/out 2> .$signal/err; echo $? > .$signal/status
    mv .pauses invoices/* .$signal
  done 2> /dev/null
  rm orders/72.txt
  export SEND=' seconds=20 run_script write-invoices.sh

# complete FOLDER NUMBER: the invoice is there, with all its lines.
complete() {
  local text
  [ -f "$sandbox/$1/$2.txt" ] || return 1
  text=$(<"$sandbox/$1/$2.txt")
  [[ $text == *"order $2"*"customer: C$2"*"item: lamp"*"price: $2.00"*"Thank you"* ]]
}
err=${err%%$'\n'*}
complete invoices 71 || fail "When nobody stops the script, the invoice isn't complete.${err:+ Bash says: ${err#*write-invoices.sh: }} Press Reset if you need the old script back."
[[ $out == *"All invoices are written."* ]] || fail "When nobody stops the script, it should still say at the end: All invoices are written."
[ "$status" = 0 ] || fail "When nobody stops the script, it should end with status 0. It ended with $status."
# Without them, the signals below would have come at another moment, or not at all.
pauses=()
[ ! -e "$sandbox/.pauses" ] || mapfile -t pauses < "$sandbox/.pauses"
[ ${#pauses[@]} = 2 ] || fail "There should be two pauses in every invoice, sleep 1, as before. Press Reset if you need the old script back."

for signal in TERM INT; do
  case $signal in
    TERM) how="After kill (TERM) in the middle of an invoice" ;;
    INT) how="With kill (TERM) it works. But after Ctrl+C (INT) in the middle of an invoice" ;;
  esac
  said=$(<"$sandbox/.$signal/out")$'\n'$(<"$sandbox/.$signal/err") status=$(<"$sandbox/.$signal/status")
  if ! complete ".$signal" 71; then
    [ -f "$sandbox/.$signal/71.txt" ] || fail "$how, that invoice is gone. The script should finish it."
    fail "$how, the script ends at once, and that invoice stays half written."
  fi
  [ ! -e "$sandbox/.$signal/72.txt" ] || fail "$how, the script finishes that invoice, but then goes on with the next one."
  [[ $said == *"Stopped after order 71."* ]] || fail "$how, the script finishes and stops. But it doesn't say: Stopped after order 71."
  [[ $said != *"All invoices are written."* ]] || fail "$how, the script stops, but it still claims: All invoices are written."
  [ "$status" != 0 ] || fail "$how, the script stops, but with status 0, as if all invoices were written. It should be 1."
  [ "$status" = 1 ] || fail "$how, the script should end with status 1. It ended with $status."
done
pass "However somebody stops it, there are no half invoices any more."
