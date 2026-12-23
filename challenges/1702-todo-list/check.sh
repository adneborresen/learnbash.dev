# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script todo.sh executable

# One run for all calls. Each has its own list; what it printed and what the
# list was afterwards go into files: .1.out, .1.err, .1.status, .1.list, ...
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='n=0
  try() { ./todo.sh "$@" > .$n.out 2> .$n.err; echo $? > .$n.status; cp todo.txt .$n.list 2> /dev/null; n=$((n + 1)); }
  fill() { cp .full todo.txt; }
  cat > .full <<"END"
Order   tape & "glue"
Scan C:\new\labels
Water *
Order   tape & "glue"
  call Femi
Buy tea
END
  rm -f todo.txt; try list; try add "Clean  C:\tmp & *"; try add "-n"; : > todo.txt; try list
  fill; try list; try "done" 4; fill; try "done" 6
  for wrong in 7 0 2,4 two ""; do fill; try "done" "$wrong"; done
  fill; try; try remove 2; try add; try add Buy milk; try add ""; try "done"' seconds=25 run_script todo.sh list all
cp "$sandbox/todo.txt" "$sandbox/.18.list" 2> /dev/null
echo "$status" > "$sandbox/.18.status"
printf '%s' "$out" > "$sandbox/.18.out"
printf '%s' "$err" > "$sandbox/.18.err"
full=$(<"$sandbox/.full")

load() { # load N: the results of that call
  out=$(<"$sandbox/.$1.out") err=$(<"$sandbox/.$1.err") status=$(<"$sandbox/.$1.status")
  list="" complaint=${err%%$'\n'*}
  [ ! -f "$sandbox/.$1.list" ] || list=$(<"$sandbox/.$1.list")
  complaint=${complaint:+  On the error output: ${complaint#*todo.sh: }}
}
line() { sed -n "$1p" <<<"$2"; } # line N TEXT

# works N CALL OUTPUT SITUATION: a call that should succeed.
works() {
  local i=1 want got
  load "$1"
  while IFS= read -r want; do
    got=$(line $i "$out")
    [ "$got" = "$want" ] || fail "$4, line $i of the output of $2 should be: $want  It is: ${got:-empty}$complaint"
    i=$((i + 1))
  done <<<"$3"
  got=$(line $i "$out")
  [ -z "$got" ] || fail "$4, $2 prints more than it should: $got"
  [ -z "$err" ] || fail "$4, $2 prints the right thing, but there is an error message.$complaint"
  [ "$status" = 0 ] || fail "$4, $2 prints the right thing, but the exit status is $status. It should be 0."
}
# now_holds TEXT SITUATION: the list after that call.
now_holds() {
  local i=1 want got
  [ "$list" != "$1" ] || return 0
  while IFS= read -r want; do
    got=$(line $i "$list")
    [ "$got" = "$want" ] || fail "$2, line $i of ~/todo.txt should be: $want  It is: ${got:-empty}"
    i=$((i + 1))
  done <<<"$1"
  fail "$2, ~/todo.txt has more lines than it should: $(line $i "$list")"
}

works 0 "./todo.sh list" "Nothing to do" "Without a file ~/todo.txt"
works 1 "./todo.sh add 'Clean  C:\\tmp & *'" 'Added: Clean  C:\tmp & *' "With no tasks yet"
now_holds 'Clean  C:\tmp & *' "After ./todo.sh add 'Clean  C:\\tmp & *'"
load 2
now_holds $'Clean  C:\\tmp & *\n-n' "After a second ./todo.sh add, with the text -n"
works 3 "./todo.sh list" "Nothing to do" "With an empty file ~/todo.txt"

n=1 want=""
while IFS= read -r task; do
  want+="$n. $task"$'\n' n=$((n + 1))
done <<<"$full"
works 4 "./todo.sh list" "${want%$'\n'}" "With six tasks"
[ "$list" = "$full" ] || fail "./todo.sh list should only show the tasks, but afterwards ~/todo.txt has changed."

works 5 "./todo.sh done 4" "Done: $(line 4 "$full")" "With six tasks"
[ "$(grep -c '^Order' <<<"$list")" != 0 ] || fail "Tasks 1 and 4 have the same text. After ./todo.sh done 4, both are gone. Only number 4 is done."
now_holds "$(sed 4d <<<"$full")" "After ./todo.sh done 4"
works 6 "./todo.sh done 6" "Done: Buy tea" "With six tasks"
now_holds "$(sed 6d <<<"$full")" "After ./todo.sh done 6"

# refused N CALL STATUS WHY
refused() {
  load "$1"
  [ "$list" = "$full" ] || fail "$4, but $2 changes ~/todo.txt. It had 6 tasks before and has $(grep -c . <<<"$list") now."
  [ -z "$out" ] || fail "$4, but $2 prints on the normal output: ${out%%$'\n'*}"
  if [ "$3" = 2 ]; then
    [[ $err == *[Uu]sage:*"todo.sh add TEXT | list | done NUMBER"* ]] || fail "$4, so $2 should print on the error output: Usage: ./todo.sh add TEXT | list | done NUMBER  It printed: ${err:-nothing}"
  else
    [ -n "$err" ] || fail "$4, but $2 doesn't say so on the error output."
  fi
  [ "$status" = "$3" ] || fail "$4. $2 says so, but the exit status is $status. It should be $3."
}
refused 7 "./todo.sh done 7" 1 "There are only six tasks"
refused 8 "./todo.sh done 0" 1 "There is no task number 0"
refused 9 "./todo.sh done 2,4" 1 "\"2,4\" isn't the number of a task"
refused 10 "./todo.sh done two" 1 "\"two\" isn't a number"
# Somebody may well see an empty number as a wrong command.
load 11
[ "$status" = 2 ] || refused 11 './todo.sh done ""' 1 "An empty text isn't the number of a task"
[ "$list" = "$full" ] || fail "./todo.sh done \"\" changes ~/todo.txt, although nobody said which task is done. It had 6 tasks before and has $(grep -c . <<<"$list") now."
refused 12 "./todo.sh" 2 "Nothing says what to do"
refused 13 "./todo.sh remove 2" 2 "There is no job called \"remove\""
refused 14 "./todo.sh add" 2 "There is no text"
refused 15 "./todo.sh add Buy milk" 2 "The text has no quotes, so add gets two arguments"
refused 16 './todo.sh add ""' 2 "The text is empty"
refused 17 "./todo.sh done" 2 "The number is missing"
refused 18 "./todo.sh list all" 2 "The job list takes no arguments"
pass "Added, listed, done: and nothing gets lost behind the radiator any more."
