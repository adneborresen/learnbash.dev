# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged orders.txt print-slip || fail "~/orders.txt or ~/print-slip has changed. Press Reset to get them back; only ~/slip.sh needs a change."
need_script slip.sh executable

shopt -s nullglob dotglob
in_tmp=(/tmp/*)
in_home=("$LEARNER_HOME"/*)

# One run for both tries: first two different orders, then the same one twice.
# While the first slip is waiting for the printer, the other table prints one
# from start to end: that is what can happen when two run at once.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf slips first; mkdir -p slips .tmp; export TMPDIR=$HOME/.tmp
printf "%s\n" "2001 rope" "2002 paint" "2001 anchor" "2002 brush" "2002 a  roller" > orders.txt
cat > print-slip <<"END"
#!/bin/bash
if [ -z "$OTHER_TABLE" ]; then
  export OTHER_TABLE=printing
  ~/slip.sh "$OTHER_ORDER"
fi
{ echo "Order $1"; cat "$2"; } > ~/slips/"$1".txt
END
export OTHER_ORDER=2002; ./slip.sh 2001 2> first.err; mv slips first; mkdir slips
export OTHER_ORDER=2001' seconds=10 run_script slip.sh 2001
read -r complaint < "$sandbox/first.err" || true
complaint=${complaint:+ Bash says: ${complaint#*slip.sh: }}

# Scratch files in /tmp are outside the copy: look, then clean up.
left=("$sandbox"/.tmp/*)
for file in /tmp/*; do
  [[ " ${in_tmp[*]} " == *" $file "* ]] || { left+=("$file"); rm -rf "$file"; }
done
for file in "$sandbox"/*; do
  name=${file#"$sandbox/"}
  case $name in .tmp | slips | first | first.err) continue ;; esac
  [[ " ${in_home[*]} " == *"/$name "* ]] || left+=("$file")
done

# slip FOLDER NUMBER: the text of that slip.
slip() { [ ! -f "$sandbox/$1/$2.txt" ] || cat "$sandbox/$1/$2.txt"; }

if [ "$(slip first 2002)" != $'Order 2002\na  roller\nbrush\npaint' ]; then
  products=$(slip first 2002)
  products=${products#"Order 2002"} products=${products#$'\n'}
  [ -n "$products" ] || fail "The slip of order 2002 should show its products: a  roller, brush, paint. It shows none. Is the file that gets printed the same one that was written?$complaint"
  fail "The slip of order 2002 should show its products: a  roller, brush, paint. It shows: ${products//$'\n'/, }$complaint"
fi
if [ "$(slip first 2001)" != $'Order 2001\nanchor\nrope' ]; then
  products=$(slip first 2001)
  products=${products#"Order 2001"} products=${products#$'\n'}
  [ -z "$products" ] || fail "Two slips at once: the one of order 2001 shows ${products//$'\n'/, }. It should be anchor and rope. The other run wrote into the same file."
  fail "Two slips at once: the one of order 2001 is empty. The other run used the same file and has deleted it."
fi
[ "$(slip slips 2001)" = $'Order 2001\nanchor\nrope' ] || fail "It works for two different orders. But when both tables print order 2001, they share a file again, and the first to finish deletes it."
if ((${#left[@]} > 0)); then
  fail "Every run has its own scratch file now. But it is still there afterwards: ${left[0]##*/}. The script should delete the file it made."
fi
pass "Every run writes to a file of its own, and tidies it away."
