# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script todo.sh executable

# One run for all calls. What each printed and what the list was afterwards go
# into files: .0.out, .0.err, .0.status, .0.list, .1.out, ...
full='Order   tape & "glue"
Scan C:\new\labels
Water *
Order   tape & "glue"
  call Femi
Buy tea'
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='n=0
  try() {
    ./todo.sh "$@" > .$n.out 2> .$n.err; echo $? > .$n.status
    [ ! -f todo.txt ] || printf "%s\n" "$(<todo.txt)" > .$n.list
    n=$((n + 1))
  }
  printf "%s\n" "$full" > .full
  rm -f todo.txt; try list; try add "Clean  C:\tmp & *"; try add "Buy milk"; try "done" 1; try "done" 1; try list
  cat .full > todo.txt; try list; try "done" 4; cat .full > todo.txt
  try "done" 7; try "done" 0; try "done" 2,4; cat .full > todo.txt
  try; try remove 2; try add Buy milk; try add ""; try "done"; cat .full > todo.txt'
prepare="full='$full'; $prepare" seconds=25 run_script todo.sh list all
[ ! -f "$sandbox/todo.txt" ] || printf '%s\n' "$(<"$sandbox/todo.txt")" > "$sandbox/.16.list"
echo "$status" > "$sandbox/.16.status"
printf '%s' "$out" > "$sandbox/.16.out"
printf '%s' "$err" > "$sandbox/.16.err"

load() { # load N: the results of that call
  out=$(<"$sandbox/.$1.out") err=$(<"$sandbox/.$1.err") status=$(<"$sandbox/.$1.status")
  list="" complaint=${err%%$'\n'*}
  [ ! -f "$sandbox/.$1.list" ] || list=$(<"$sandbox/.$1.list")
  complaint=${complaint:+  On the error output: ${complaint#*todo.sh: }}
}

# compare WHERE WANT GOT: fails at the first line that differs.
compare() {
  local a b i want got
  [ "$2" != "$3" ] || return 0
  mapfile -t want <<<"$2"
  mapfile -t got <<<"$3"
  for i in "${!want[@]}"; do
    [ "${want[i]}" != "${got[i]-}" ] || continue
    read -r -a a <<<"${want[i]}"
    read -r -a b <<<"${got[i]-}"
    [ "${a[*]}" != "${b[*]}" ] || fail "$1, line $((i + 1)) has the right words, but not the same spaces. With a · for each space, it should be: ${want[i]// /·}  It is: ${got[i]// /·}"
    fail "$1, line $((i + 1)) should be: ${want[i]}  It is: ${got[i]:-empty}$complaint"
  done
  fail "$1, there is more than there should be: ${got[${#want[@]}]:-an empty line}"
}
# works N CALL OUTPUT SITUATION: a call that should succeed.
works() {
  load "$1"
  compare "$4: in the output of $2" "$3" "$out"
  [ -z "$err" ] || fail "$4: $2 prints the right thing, but there is an error message.$complaint"
  [ "$status" = 0 ] || fail "$4: $2 prints the right thing, but the exit status is $status. It should be 0."
}

works 0 "./todo.sh list" "Nothing to do" "There is no file ~/todo.txt"
works 1 "./todo.sh add 'Clean  C:\\tmp & *'" 'Added: Clean  C:\tmp & *' "The first task"
compare "After ./todo.sh add 'Clean  C:\\tmp & *': in ~/todo.txt" 'Clean  C:\tmp & *' "$list"
works 2 './todo.sh add "Buy milk"' 'Added: Buy milk' "The second task"
compare "After a second task, \"Buy milk\": in ~/todo.txt" $'Clean  C:\\tmp & *\nBuy milk' "$list"
works 3 "./todo.sh done 1" 'Done: Clean  C:\tmp & *' "Two tasks are on the list"
compare "Of two tasks, the first is done: in ~/todo.txt" "Buy milk" "$list"
works 4 "./todo.sh done 1" "Done: Buy milk" "One task is left"
[ -z "$list" ] || fail "The last task is done, but ~/todo.txt still says: ${list%%$'\n'*}"
works 5 "./todo.sh list" "Nothing to do" "The last task is done, and ~/todo.txt is empty"

mapfile -t tasks <<<"$full"
numbered="" rest=""
for i in "${!tasks[@]}"; do
  numbered+="$((i + 1)). ${tasks[i]}"$'\n'
  [ "$i" = 3 ] || rest+=${tasks[i]}$'\n'
done
works 6 "./todo.sh list" "${numbered%$'\n'}" "Six tasks"
[ "$list" = "$full" ] || fail "./todo.sh list should only show the tasks, but afterwards ~/todo.txt has changed."
works 7 "./todo.sh done 4" "Done: ${tasks[3]}" "Six tasks"
[[ $list == *"${tasks[3]}"* ]] || fail "Tasks 1 and 4 have the same text. After ./todo.sh done 4, both are gone. Only number 4 is done."
compare "Of six tasks, number 4 is done: in ~/todo.txt" "${rest%$'\n'}" "$list"

# refused N CALL STATUS WHY
refused() {
  load "$1"
  if [ "$list" != "$full" ]; then
    mapfile -t list <<<"$list"
    fail "$4, but $2 changes ~/todo.txt. It had 6 lines before. Now it has ${#list[@]}, and the first is: ${list[0]:-empty}"
  fi
  [ -z "$out" ] || fail "$4, but $2 prints on the normal output: ${out%%$'\n'*}"
  if [ "$3" = 2 ]; then
    [[ $err == *[Uu]sage:*"todo.sh add TEXT | list | done NUMBER"* ]] || fail "$4, so $2 should print on the error output: Usage: ./todo.sh add TEXT | list | done NUMBER  It printed: ${err:-nothing}"
  else
    [ -n "$err" ] || fail "$4, but $2 doesn't say so on the error output."
  fi
  [ "$status" = "$3" ] || fail "$4. $2 says so, but the exit status is $status. It should be $3."
}
refused 8 "./todo.sh done 7" 1 "There are only six tasks"
refused 9 "./todo.sh done 0" 1 "There is no task number 0"
refused 10 "./todo.sh done 2,4" 1 "\"2,4\" isn't the number of a task"
refused 11 "./todo.sh" 2 "Nothing says what to do"
refused 12 "./todo.sh remove 2" 2 "There is no job called \"remove\""
refused 13 "./todo.sh add Buy milk" 2 "Without quotes, add gets two arguments"
refused 14 './todo.sh add ""' 2 "The text is empty"
refused 15 "./todo.sh done" 2 "The number is missing"
refused 16 "./todo.sh list all" 2 "The job list takes no arguments"
pass "Added, listed, done: and nothing gets lost behind the radiator any more."
