# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged count-stock.sh || fail "~/count-stock.sh has changed. Press Reset to get it back; only ~/stocktake.sh needs a change."
need_script stocktake.sh executable

# Three evenings in one run: all is well, the north fails, the south fails. The check brings its own count.
# It notes whether the other one has started before it is done, and the one that is named takes longer.
# (Reading from a pipe that nobody writes to is a pause without starting a process.)
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='mkfifo .pause
cat > count-stock.sh <<"END"
#!/bin/bash
pause() { read -r -t "$1" <> ~/.pause; }
case $1 in north) other=south pieces=1500 ;; south) other=north pieces=700 ;; esac
echo > ~/.began.$1
for ((i = 0; i < 20; i++)); do [ -e ~/.began.$other ] && break; pause 0.1; done
[ -e ~/.began.$other ] || echo > ~/.alone
read -r slow fails < ~/.evening
[ $slow != $1 ] || pause 0.4
if [ $fails = $1 ]; then echo > ~/.ended.$1; exit 1; fi
echo $pieces > ~/$1.txt
echo > ~/.ended.$1
END
  evening() { echo 1 > north.txt; echo 2 > south.txt; echo "$1 $2" > .evening; }
  evening south none
  ./stocktake.sh > .none.out 2> .none.err; echo $? > .none.status
  if [ "$(<.none.out)" = "Total: 2200 pieces" ]; then
    rm .began.* .ended.*
    evening north north
    ./stocktake.sh > .north.out 2> .north.err; echo $? > .north.status
    for ((i = 0; i < 20; i++)); do [ -e .ended.north ] && [ -e .ended.south ] && break; read -r -t 0.1 <> .pause; done
    if [[ $(<.north.out) != *Total* ]]; then rm .began.*; last=yes; fi
  fi
  [ -n "$last" ] || echo exit > stocktake.sh     # there is something to say already
  evening south south' seconds=20 run_script stocktake.sh
echo "$out" > "$sandbox/.south.out"
echo "$status" > "$sandbox/.south.status"
[ -z "$err" ] || echo "$err" > "$sandbox/.south.err"

out=$(<"$sandbox/.none.out") status=$(<"$sandbox/.none.status") err=""
read -r err < "$sandbox/.none.err" || true
err=${err:+  Bash says: ${err#*stocktake.sh: }}
for where in north south; do
  [ -e "$sandbox/.began.$where" ] || fail "~/stocktake.sh doesn't start ~/count-stock.sh $where any more.$err"
done
[ ! -e "$sandbox/.alone" ] || fail "The second count only starts when the first has finished. They should run at the same time."
case $out in
  "Total: 2200 pieces") ;;
  *"Total: 3 pieces"*) fail "The script adds up before the counting is done: its total is still the one from the evening before." ;;
  *"Total: 1502 pieces"*) fail "The script waits for the count in the north, but not for the one in the south. If that takes longer, its number is still the old one." ;;
  *) fail "When both counts work, the script should print one line: Total: … pieces.  It printed: ${out:-nothing}$err" ;;
esac
[ "$status" = 0 ] || fail "When both counts work, ~/stocktake.sh should end with status 0. It ended with $status."

for where in north south; do
  out=$(<"$sandbox/.$where.out") status=$(<"$sandbox/.$where.status")
  [[ $out != *Total* ]] || fail "When the count in the $where fails, the script still prints a total: ${out%%$'\n'*}  It uses the old number from the $where."
  [ "$status" != 0 ] || fail "When the count in the $where fails, there is no total. But the script ends with status 0, as if everything was fine."
  [ "$status" = 1 ] || fail "When the count in the $where fails, the script should end with status 1. It ended with $status."
  [ -s "$sandbox/.$where.err" ] || [ -z "$out" ] || fail "When the count in the $where fails, the script says so on the normal output: ${out%%$'\n'*}  Send the message to the error output with >&2."
  [ -s "$sandbox/.$where.err" ] || fail "When the count in the $where fails, the script stops without a word. Print a message on the error output."
done
pass "Both counts at the same time, and no total before both are done."
