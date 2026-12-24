# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script leap-year.sh executable

# One run for all cases. Case N leaves its output in .N.out, .N.err and .N.status.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='n=0
  try() { n=$((n + 1)); ./leap-year.sh "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try 2028; try 2027; try 1900; try 2000; try 2200; try soon; try 2028x' seconds=20 run_script leap-year.sh
none=$status none_out=$out none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }

answers() { # answers CASE YEAR STATUS: 0 for a leap year, 1 for another
  local want="$2 is a leap year."
  [ "$3" = 0 ] || want="$2 is not a leap year."
  load "$1"
  [ "$out" = "$want" ] || fail "./leap-year.sh $2 should print: $want  It printed: ${out:-nothing}${err:+  On the error output: ${err%%$'\n'*}}"
  [ "$status" = "$3" ] || fail "./leap-year.sh $2 prints the right answer, but ends with exit status $status. It should be $3."
}
refuses() { # refuses HOW STATUS OUT ERR
  [ -z "$3" ] || fail "$1, nothing should come out on the normal output. This did: ${3%%$'\n'*}"
  [ -n "$4" ] || fail "$1, the script says nothing. There should be a message on the error output."
  [ "$2" = 2 ] || fail "$1, the exit status should be 2. It was $2."
}
answers 1 2028 0
answers 2 2027 1
answers 3 1900 1
answers 4 2000 0
answers 5 2200 1
load 6; refuses "With ./leap-year.sh soon" "$status" "$out" "$err"
load 7; refuses "With ./leap-year.sh 2028x" "$status" "$out" "$err"
refuses "Without an argument" "$none" "$none_out" "$none_err"
pass "Right for every century, and honest about words that aren't years."
