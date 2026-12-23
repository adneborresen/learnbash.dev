# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script caesar.sh executable

# One run for all cases, all with the same text. Case N leaves its output in .N.out, .N.err and .N.status.
text='The quick brown fox jumps over the lazy dog.

  C:\new\table is 100% UP & AWAY,   but WHY? *'
# shellcheck disable=SC2016 # runs in the copy of the home folder
stdin=$text prepare='cat > .text; tr a-zA-Z v-za-uV-ZA-U < .text > .hidden
  n=0
  try() { n=$((n + 1)); from=$1; shift; ./caesar.sh "$@" < "$from" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try .text 4; try .hidden -d 21; try .text 25; try .text 26; try .text 0; try .text three' seconds=20 run_script caesar.sh
none=$status none_out=$out none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }

gives() { # gives CASE ARGUMENTS EXPECTED: compares line by line
  local i want got
  load "$1"
  [ -n "$out" ] || fail "./caesar.sh $2 printed nothing.${err:+  On the error output: ${err%%$'\n'*}}"
  mapfile -t want <<<"$3"
  mapfile -t got < "$sandbox/.$1.out"
  for ((i = 0; i < ${#want[@]}; i++)); do
    ((i < ${#got[@]})) || {
      ((i < ${#want[@]} - 1)) || fail "./caesar.sh $2 loses the last line of the text. It is a line without a newline at its end."
      fail "./caesar.sh $2 should print ${#want[@]} lines, as many as it got. It printed ${#got[@]}. This one is missing: ${want[i]:-(empty)}"
    }
    [ "${got[i]}" = "${want[i]}" ] || fail "With ./caesar.sh $2, line $((i + 1)) should be: ${want[i]:-(empty)}  It is: ${got[i]:-(empty)}"
  done
  ((${#got[@]} == ${#want[@]})) || fail "./caesar.sh $2 should print ${#want[@]} lines, as many as it got. It printed ${#got[@]}."
  [ "$status" = 0 ] || fail "./caesar.sh $2 prints the right text, but ends with exit status $status instead of 0."
}
refuses() { # refuses HOW STATUS OUT ERR
  [ -z "$3" ] || fail "$1, nothing should come out on the normal output. This did: ${3%%$'\n'*}"
  [ -n "$4" ] || fail "$1, the script says nothing. There should be a message on the error output."
  [ "$2" = 1 ] || fail "$1, the exit status should be 1. It was $2."
}
gives 1 4 "$(tr a-zA-Z e-za-dE-ZA-D <<<"$text")"
gives 2 "-d 21" "$text"
gives 3 25 "$(tr a-zA-Z za-yZA-Y <<<"$text")"
load 4; refuses "With the number 26" "$status" "$out" "$err"
load 5; refuses "With the number 0" "$status" "$out" "$err"
load 6; refuses "With \"three\" instead of a number" "$status" "$out" "$err"
refuses "Without a number" "$none" "$none_out" "$none_err"
pass "There and back again. Have you read ~/letter.txt?"
