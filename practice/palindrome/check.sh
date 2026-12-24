# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script palindrome.sh executable

# One run for all texts. Text N leaves its output in .N.out, .N.err and .N.status.
yes1="Was it a car or a cat I saw?"
yes2="Madam, I'm Adam"
yes3="* 12.02.2021 *"
no1="Madam, I am Adam"
no2="Level 42"
no3="?!"
prepare="n=0
  try() { n=\$((n + 1)); ./palindrome.sh \"\$@\" > .\$n.out 2> .\$n.err; echo \$? > .\$n.status; }
  try '$yes1'; try \"$yes2\"; try '$yes3'; try '$no1'; try '$no2'; try '$no3'" seconds=20 run_script palindrome.sh
none=$status none_out=$out
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }

says() { # says CASE TEXT yes|no [WHY]
  load "$1"
  [ "$out" = "$3" ] || fail "./palindrome.sh \"$2\" should print: $3  It printed: ${out:-nothing}${err:+  On the error output: ${err%%$'\n'*}}${out:+${4:+  ($4)}}"
  if [ "$3" = yes ] && [ "$status" != 0 ]; then
    fail "./palindrome.sh \"$2\" says yes, but ends with exit status $status. It should be 0."
  elif [ "$3" = no ] && [ "$status" != 1 ]; then
    fail "./palindrome.sh \"$2\" says no, but ends with exit status $status. It should be 1."
  fi
}
says 1 "$yes1" yes
says 4 "$no1" no
says 2 "$yes2" yes
says 3 "$yes3" yes
says 5 "$no2" no "The digits count too."
says 6 "$no3" no "There is no letter or digit in it."
if [ "$none_out" != no ] || [ "$none" != 1 ]; then
  fail "Without a text, the script should print no and end with exit status 1. It printed ${none_out:-nothing} and ended with $none."
fi
pass "Correct for cars, cats and Adam, in both directions."
