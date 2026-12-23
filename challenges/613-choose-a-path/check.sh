# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script shop.sh executable

# One run for all words. Each gives a record: state before, word, exit status,
# state after, output, error output. The last one is ./shop.sh without a word.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='mkdir -p website
  try() {
    echo "$1" > website/state.txt
    ./shop.sh "$2" > .out 2> .err
    printf "%s|%s|%s|%s|" "$1" "$2" $? "$(<website/state.txt)"
    o=$(<.out) e=$(<.err)
    printf "%s|%s\n" "${o//$'\''\n'\''/ / }" "${e%%$'\''\n'\''*}"
  }
  try closed open; try open close; try open closed; try closed state; try open clsoe; try closed opened
  echo closed > website/state.txt' seconds=8 run_script shop.sh
mapfile -t records <<<"$out"
records[6]="closed||$status|$(<"$sandbox/website/state.txt")|${records[6]-}|${err%%$'\n'*}"

known() { # known RECORD STATE_AFTER OUTPUT
  local before word status after output error
  IFS='|' read -r before word status after output error <<<"$1"
  [[ "$output$error" != "Unknown command"* ]] || fail "./shop.sh $word is one of the commands, but the script says it's unknown."
  [ "$after" = "$2" ] || fail "After ./shop.sh $word, ~/website/state.txt should say: $2  It says: ${after:-nothing}${error:+  Error: $error}"
  [ "$output" = "$3" ] || fail "./shop.sh $word should print: $3  It printed: ${output:-nothing}"
  [ "$status" = 0 ] || fail "./shop.sh $word works, but it ends with exit status $status instead of 0."
}
unknown() { # unknown RECORD
  local before word status after output error shown
  IFS='|' read -r before word status after output error <<<"$1"
  shown=${word:-'(without a word)'}
  [ "$after" = "$before" ] || fail "./shop.sh $shown isn't a known command, but ~/website/state.txt changed from \"$before\" to \"$after\"."
  [ -n "$output$error" ] || fail "./shop.sh $shown isn't a known command, but the script says nothing about it."
  [ -z "$output" ] || fail "For ./shop.sh $shown, the message belongs on the error output. This came out on the normal output: $output"
  [ "${error% }" = "Unknown command:${word:+ $word}" ] || fail "For ./shop.sh $shown, the error output should say: Unknown command: $word  It says: $error"
  [ "$status" = 1 ] || fail "./shop.sh $shown should end with exit status 1. It ended with $status."
}
known "${records[0]}" open "The shop is open."
known "${records[1]}" closed "The shop is closed."
known "${records[2]}" closed "The shop is closed."
known "${records[3]}" closed closed
unknown "${records[4]}"
unknown "${records[5]}"
unknown "${records[6]}"
pass "The shop does what it's told, and nothing else."
