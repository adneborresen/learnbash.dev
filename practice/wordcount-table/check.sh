# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script top-words.sh executable

# One run for all cases. Case N leaves its output in .N.out, .N.err and .N.status.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rows() { local i; for ((i = 0; i < $1; i++)); do printf "%s\n" "$2"; done; }
  { rows 4 "cup, 10 mug."; rows 3 "jug"; printf "Jug"; } > "tea room.txt"
  { rows 5 "JUG; mug (cup)"; echo "cup 7 mug"; } > kitchen.txt
  printf "%s\n" "The tea is hot. The TEA is strong, the tea-pot is old. Is it tea time?" > text.txt
  n=0
  try() { n=$((n + 1)); ./top-words.sh "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try 3 < text.txt
  try 3 "tea room.txt" kitchen.txt
  try 50 "tea room.txt"
  try 3 text.txt no-such.txt
  try many text.txt
  try 0 text.txt' seconds=20 run_script top-words.sh
none=$status none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }

gives() { # gives CASE HOW LINE...
  local how=$2 i=0 want number word rest lines
  load "$1"
  shift 2
  [ -n "$out" ] || fail "$how, the script prints nothing.${err:+  On the error output: ${err%%$'\n'*}}"
  mapfile -t lines <<<"$out"
  for want in "$@"; do
    read -r number word rest <<<"${lines[i]-}"
    [ "$number $word${rest:+ $rest}" = "$want" ] ||
      fail "$how, line $((i + 1)) should be: $want  It is: ${lines[i]:-missing}"
    i=$((i + 1))
  done
  ((${#lines[@]} == $#)) || fail "$how, the script should print $# lines. It printed ${#lines[@]}."
  [ "$status" = 0 ] || fail "$how, the words are right, but the exit status is $status instead of 0."
}
refuses() { # refuses HOW STATUS ERR
  [ -n "$3" ] || fail "$1, the script says nothing on the error output. There should be a message."
  [ "$2" = 1 ] || fail "$1, the exit status should be 1. It was $2."
}
gives 1 'With 3 as the number and "The tea is hot. The TEA is strong, the tea-pot is old. Is it tea time?" on standard input' "4 is" "4 tea" "3 the"
gives 2 "With two files that together have 10 cups, 10 mugs and 9 jugs (the last jug of the first file has no newline after it)" "10 cup" "10 mug" "9 jug"
gives 3 "With 50 as the number and a file with only three different words, one of them at the very end without a newline" "4 cup" "4 jug" "4 mug"
load 4; refuses "If one of two files doesn't exist" "$status" "$err"
load 5; refuses "With \"many\" instead of a number" "$status" "$err"
load 6; refuses "With 0 as the number" "$status" "$err"
refuses "Without a number" "$none" "$none_err"
pass "Counted, ranked and cut to size, from files or from standard input."
