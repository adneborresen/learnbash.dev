# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script convert executable

# One run for all cases. Case N leaves its output in .N.out, .N.err and .N.status.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='n=0
  try() { n=$((n + 1)); ./convert "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try 100F; try 36.6C; try -40c; try 31f; try 12; try warmC; try 21K' seconds=12 run_script convert
none=$status none_out=$out none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }

converts() { # converts CASE INPUT RESULT
  load "$1"
  [ "$out" = "$3" ] || fail "./convert $2 should print: $3  It printed: ${out:-nothing}${err:+  On the error output: ${err%%$'\n'*}}"
  [ "$status" = 0 ] || fail "./convert $2 prints the right result, but ends with exit status $status instead of 0."
}
refuses() { # refuses HOW STATUS OUT ERR
  [ -z "$3" ] || fail "$1, nothing should come out on the normal output. This did: ${3%%$'\n'*}"
  [ -n "$4" ] || fail "$1, the script says nothing. There should be a message on the error output."
  [ "$2" = 1 ] || fail "$1, the exit status should be 1. It was $2."
}
converts 1 100F 37.8C
converts 2 36.6C 97.9F
converts 3 -40c -40.0F
converts 4 31f -0.6C
load 5; refuses "With ./convert 12 (no letter)" "$status" "$out" "$err"
load 6; refuses "With ./convert warmC" "$status" "$out" "$err"
load 7; refuses "With ./convert 21K" "$status" "$out" "$err"
refuses "Without an argument" "$none" "$none_out" "$none_err"
pass "Both directions, properly rounded, and no opinion about warmC."
