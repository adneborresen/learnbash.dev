# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
shopt -s extglob
need_script fizzbuzz.sh executable

# One run for all cases. The Nth leaves its output in .N.out, .N.err and .N.status.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='n=0
  try() { n=$((n + 1)); ./fizzbuzz.sh "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try 7; try 31; try ten; try 3.5' seconds=20 run_script fizzbuzz.sh
none=$status none_out=$out none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }

counts_to() { # counts_to NUMBER: $out is right for that number
  local i want got lines
  [ -n "$out" ] || fail "./fizzbuzz.sh $1 printed nothing.${err:+  On the error output: ${err%%$'\n'*}}"
  mapfile -t lines <<<"$out"
  for ((i = 1; i <= $1; i++)); do
    want=""
    ((i % 3)) || want=Fizz
    ((i % 5)) || want+=Buzz
    want=${want:-$i}
    ((i <= ${#lines[@]})) || fail "./fizzbuzz.sh $1 stops after ${#lines[@]} lines. Line $i should be: $want"
    got=${lines[i - 1]%%+([[:blank:]])}
    [ "$got" = "$want" ] || fail "With ./fizzbuzz.sh $1, line $i should be: $want  It is: ${got:-empty}"
  done
  ((${#lines[@]} == $1)) || fail "./fizzbuzz.sh $1 should stop at $1, but it prints ${#lines[@]} lines."
  [ "$status" = 0 ] || fail "./fizzbuzz.sh $1 prints the right lines, but ends with exit status $status instead of 0."
}
refuses() { # refuses HOW STATUS OUT ERR
  [ -z "$3" ] || fail "$1, nothing should come out on the normal output. This did: ${3%%$'\n'*}"
  [ -n "$4" ] || fail "$1, the script says nothing. It should explain itself on the error output."
  [ "$2" = 1 ] || fail "$1, the exit status should be 1. It was $2."
}
load 1; counts_to 7
load 2; counts_to 31
load 3; refuses "With ./fizzbuzz.sh ten" "$status" "$out" "$err"
load 4; refuses "With ./fizzbuzz.sh 3.5" "$status" "$out" "$err"
refuses "Without an argument" "$none" "$none_out" "$none_err"
pass "Fizz, buzz and every number in between. You'd have got the job."
