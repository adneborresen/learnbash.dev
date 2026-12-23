# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script roman.sh executable

# One run for all numbers. Number N of the list leaves its output in .N.out, .N.err and .N.status.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='n=0
  try() { n=$((n + 1)); ./roman.sh "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try 888; try 1444; try 3999; try 0090; try 0; try 4000; try 12a' seconds=15 run_script roman.sh
none=$status none_out=$out none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }

writes() { # writes CASE NUMBER ROMAN
  load "$1"
  [ "$out" = "$3" ] || fail "./roman.sh $2 should print: $3  It printed: ${out:-nothing}${err:+  On the error output: ${err%%$'\n'*}}"
  [ "$status" = 0 ] || fail "./roman.sh $2 prints the right numeral, but ends with exit status $status instead of 0."
}
refuses() { # refuses HOW STATUS OUT ERR
  [ -z "$3" ] || fail "$1, nothing should come out on the normal output. This did: ${3%%$'\n'*}"
  [ -n "$4" ] || fail "$1, the script says nothing. There should be a message on the error output."
  [ "$2" = 1 ] || fail "$1, the exit status should be 1. It was $2."
}
writes 1 888 DCCCLXXXVIII
writes 2 1444 MCDXLIV
writes 3 3999 MMMCMXCIX
writes 4 0090 XC
load 5; refuses "With ./roman.sh 0" "$status" "$out" "$err"
load 6; refuses "With ./roman.sh 4000" "$status" "$out" "$err"
load 7; refuses "With ./roman.sh 12a" "$status" "$out" "$err"
refuses "Without an argument" "$none" "$none_out" "$none_err"
pass "Every numeral is right, from the shortest to the longest. The clock can be engraved."
