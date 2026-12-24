# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script box-labels.sh executable

# One run for four orders. The first three print into the file .out, each with a
# line "@" at its end. A file may only grow to 64 KB, so that a loop without an
# end stops at once.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='ulimit -f 64
  for o in "4711 3" "4720 23" "4750 0"; do ./box-labels.sh $o; echo @; done > .out 2> .err' seconds=12 run_script box-labels.sh 4733 1 2> /dev/null
printed=$(<"$sandbox/.out")
[ "${#printed}" -lt 20000 ] || fail "The script prints one label after another without an end. Look at the middle part of the loop: when does it stop?"

complaint=$(head -n 1 "$sandbox/.err")
rest=$printed$'\n'$out$'\n@\n'
next() { # next ORDER BOXES: compares the next output with the right one
  local said=${rest%%@*} want="" box lines
  rest=${rest#*@$'\n'} said=${said%$'\n'}
  for ((box = 1; box <= $2; box++)); do want+="Order $1, box $box of $2"$'\n'; done
  want=${want%$'\n'}
  [ "$said" != "$want" ] || return 0
  [[ $said != *"{1.."* ]] || fail "./box-labels.sh $1 $2 still prints the braces: ${said%%$'\n'*}"
  [ -n "$said" ] || fail "./box-labels.sh $1 $2 prints nothing.${complaint:+  The first error message: ${complaint#*box-labels.sh: }}"
  lines=$(grep -c '' <<<"$said")
  [ "$lines" = "$2" ] || fail "./box-labels.sh $1 $2 should print $2 label$([ "$2" = 1 ] || echo s). It printed $lines, from \"${said%%$'\n'*}\" to \"${said##*$'\n'}\"."
  fail "./box-labels.sh $1 $2 prints $lines lines, but they aren't right. The first one is: ${said%%$'\n'*}"
}
next 4711 3
next 4720 23
none=${rest%%@*}
[ -z "$none" ] || fail "For 0 boxes, the script should print nothing. It printed: ${none%%$'\n'*}"
rest=${rest#*@$'\n'}
next 4733 1
pass "One label for each box, no more and no less."
