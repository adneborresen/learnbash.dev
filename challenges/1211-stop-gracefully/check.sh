# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script write-invoices.sh executable

# Three runs in one: stopped by TERM in the middle of the second invoice, the same with INT, and left alone.
# The pauses take no time here. The third one (in the second invoice) sends the signal to the script.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf orders invoices; mkdir -p orders invoices .TERM .INT
  for n in 71 72 73; do printf "customer: C%s\nitem: lamp\nprice: %s.00\n" $n $n > orders/$n.txt; done
  sleep() {
    echo >> ~/.pauses
    mapfile -t pauses < ~/.pauses
    if [ -n "$SEND" ] && [ ${#pauses[@]} = 3 ]; then kill -$SEND $$; fi
  }
  export -f sleep
  for signal in TERM INT; do
    rm -f .pauses invoices/*
    SEND=$signal ./write-invoices.sh > .$signal/out 2> .$signal/err; echo $? > .$signal/status
    cp invoices/* .$signal; cp .pauses .$signal/pauses
  done 2> /dev/null
  rm -f .pauses invoices/*
  export SEND=' seconds=15 run_script write-invoices.sh

# complete FOLDER NUMBER: the invoice is there, with all its lines.
complete() {
  local text
  [ -f "$sandbox/$1/$2.txt" ] || return 1
  text=$(<"$sandbox/$1/$2.txt")
  [[ $text == *"order $2"*"customer: C$2"*"item: lamp"*"price: $2.00"*"Thank you"* ]]
}
err=${err%%$'\n'*}
for number in 71 72 73; do
  complete invoices "$number" || fail "When nobody stops the script, the invoice for the $((number - 70)). of three orders isn't complete.${err:+ Bash says: ${err#*write-invoices.sh: }} Press Reset if you need the old script back."
done
[[ $out == *"All invoices are written."* ]] || fail "When nobody stops the script, it should still say at the end: All invoices are written."
[ "$status" = 0 ] || fail "When nobody stops the script, it should end with status 0. It ended with $status."

for signal in TERM INT; do
  case $signal in
    TERM) how="After kill (TERM) in the middle of the second invoice" ;;
    INT) how="With kill (TERM) it works. But after Ctrl+C (INT) in the middle of the second invoice" ;;
  esac
  said=$(<"$sandbox/.$signal/out")$'\n'$(<"$sandbox/.$signal/err") status=$(<"$sandbox/.$signal/status")
  mapfile -t pauses < "$sandbox/.$signal/pauses"
  ((${#pauses[@]} >= 3)) || fail "The script has lost its pauses. There should be two in every invoice, sleep 1. Press Reset if you need the old script back."
  if ! complete ".$signal" 72; then
    [ -f "$sandbox/.$signal/72.txt" ] || fail "$how, that invoice is gone. The script should finish it."
    fail "$how, the script ends at once, and that invoice stays half written."
  fi
  [ ! -e "$sandbox/.$signal/73.txt" ] || fail "$how, the script finishes that invoice, but then goes on with the third."
  complete ".$signal" 71 || fail "$how, the first invoice isn't complete."
  [[ $said == *"Stopped after order 72."* ]] || fail "$how, the script finishes and stops. But it doesn't say: Stopped after order 72."
  [[ $said != *"All invoices are written."* ]] || fail "$how, the script stops, but it still claims: All invoices are written."
  [ "$status" != 0 ] || fail "$how, the script stops, but with status 0, as if all invoices were written. It should be 1."
  [ "$status" = 1 ] || fail "$how, the script should end with status 1. It ended with $status."
done
pass "However somebody stops it, there are no half invoices any more."
