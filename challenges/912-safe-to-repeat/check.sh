# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged address-label.txt || fail "~/address-label.txt has changed. Press Reset to get it back; only ~/prepare.sh needs a change."
need_script prepare.sh executable

settings=$'# Settings\nlanguage=pl\nbackup-printer=table-2\nprinter=table-21'
# ready WHEN: the computer is as it should be after the last run.
ready() {
  local when=$1 file=$sandbox/settings.conf lines said=${out//$'\n'/ / }
  complaint=${err%%$'\n'*}
  complaint=${complaint:+  Bash says: ${complaint#*prepare.sh: }}
  [ -d "$sandbox/packing/slips" ] || fail "$when, there should be a folder ~/packing/slips. There isn't.$complaint"
  lines=$(grep -cx "printer=table-2" "$file")
  case $lines in
    0) fail "$when, ~/settings.conf should contain the line printer=table-2. It doesn't.${2:+ $2}$complaint" ;;
    1) ;;
    *) fail "$when, the line printer=table-2 is in ~/settings.conf $lines times. Once is enough." ;;
  esac
  [ "$(grep -vx "printer=table-2" "$file")" = "$settings" ] || fail "$when, other lines of ~/settings.conf have changed or are gone."
  [ -f "$sandbox/packing/address-label.txt" ] || fail "$when, address-label.txt should be in ~/packing. It isn't.$complaint"
  if [ "$out" != "This computer is ready." ] || [ "$status" != 0 ]; then
    fail "$when, the script should print This computer is ready. and end with 0. It printed: ${said:-nothing}  It ended with $status.$complaint"
  fi
  [ -z "$err" ] || fail "$when, everything is in place, but there is still an error message: ${err%%$'\n'*}"
}

prepare="rm -rf packing; printf '%s\n' '${settings//$'\n'/\' \'}' > settings.conf" run_script prepare.sh
ready "On a new computer" "Did something else in that file look the same?"
run_script --again prepare.sh
ready "After a second run"
# An earlier run stopped half way, because the label was missing.
prepare="rm -rf packing; mkdir packing; echo 40 > packing/tape.txt; printf '%s\n' printer=table-2 '${settings//$'\n'/\' \'}' > settings.conf
  mv address-label.txt label; ./prepare.sh > stopped.out 2> /dev/null; echo \$? > stopped.status; mv label address-label.txt" run_script prepare.sh
ready "After an earlier run that stopped half way"
[ -f "$sandbox/packing/tape.txt" ] || fail "The script removes files that were in ~/packing before. It should only add what is missing."
if [ -s "$sandbox/stopped.out" ] || [ "$(<"$sandbox/stopped.status")" = 0 ]; then
  fail "If address-label.txt is missing, the script should still stop with an error. But it says: $(head -n 1 "$sandbox/stopped.out")"
fi
pass "Run it once or ten times: the computer is ready, and nothing is there twice."
