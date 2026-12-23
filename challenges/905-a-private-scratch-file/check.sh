# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged orders.txt print-slip || fail "~/orders.txt or ~/print-slip has changed. Press Reset to get them back; only ~/slip.sh needs a change."
need_script slip.sh executable

# While the first slip is waiting for the printer, the other table prints one
# from start to end: that is what can happen when two run at once.
# shellcheck disable=SC2016 # runs in the copy of the home folder
printer='mkdir -p slips .tmp; export TMPDIR=$HOME/.tmp
rm -f slips/*
printf "%s\n" "2001 rope" "2002 paint" "2001 anchor" "2002 brush" "2002 a  roller" > orders.txt
cat > print-slip <<"END"
#!/bin/bash
if [ -z "$OTHER_TABLE" ]; then
  export OTHER_TABLE=printing
  ~/slip.sh "$OTHER_ORDER"
fi
{ echo "Order $1"; cat "$2"; } > ~/slips/"$1".txt
END
'
shopt -s nullglob dotglob
in_tmp=(/tmp/*)
in_home=("$LEARNER_HOME"/*)

# print_two FIRST OTHER: one table prints FIRST, the other one OTHER meanwhile.
print_two() {
  prepare="$printer export OTHER_ORDER=$2" run_script slip.sh "$1"
  complaint=${err%%$'\n'*}
  # Scratch files in /tmp are outside the copy: look, then clean up.
  left=("$sandbox"/.tmp/*)
  local file name
  for file in /tmp/*; do
    [[ " ${in_tmp[*]} " == *" $file "* ]] || { left+=("$file"); rm -rf "$file"; }
  done
  for file in "$sandbox"/*; do
    name=${file#"$sandbox/"}
    [[ $name == .tmp || $name == slips || " ${in_home[*]} " == *"/$name "* ]] || left+=("$file")
  done
}
# slip NUMBER: the text of that slip.
slip() { [ ! -f "$sandbox/slips/$1.txt" ] || cat "$sandbox/slips/$1.txt"; }

print_two 2001 2002
if [ "$(slip 2002)" != $'Order 2002\na  roller\nbrush\npaint' ]; then
  products=$(slip 2002)
  products=${products#"Order 2002"} products=${products#$'\n'}
  complaint=${complaint:+ Bash says: ${complaint#*slip.sh: }}
  [ -n "$products" ] || fail "The slip of order 2002 should show its products: a  roller, brush, paint. It shows none. Is the file that gets printed the same one that was written?$complaint"
  fail "The slip of order 2002 should show its products: a  roller, brush, paint. It shows: ${products//$'\n'/, }$complaint"
fi
if [ "$(slip 2001)" != $'Order 2001\nanchor\nrope' ]; then
  products=$(slip 2001)
  products=${products#"Order 2001"} products=${products#$'\n'}
  [ -z "$products" ] || fail "Two slips at once: the one of order 2001 shows ${products//$'\n'/, }. It should be anchor and rope. The other run wrote into the same file."
  fail "Two slips at once: the one of order 2001 is empty. The other run used the same file and has deleted it."
fi

print_two 2001 2001
[ "$(slip 2001)" = $'Order 2001\nanchor\nrope' ] || fail "It works for two different orders. But when both tables print order 2001, they share a file again, and the first to finish deletes it."
if ((${#left[@]} > 0)); then
  fail "Every run has its own scratch file now. But it is still there afterwards: ${left[0]##*/}. The script should delete the file it made."
fi
pass "Every run writes to a file of its own, and tidies it away."
