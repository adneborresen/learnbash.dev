# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script shop.sh executable

# One run for all words. Each gives a record: state before, word, exit status,
# state after, output, error output. The error output goes through a pipe, so
# that a script can also write to /dev/stderr. The last one is ./shop.sh open.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='mkdir -p website
  try() {
    echo "$1" > website/state.txt
    e=$(./shop.sh "${@:2}" 2>&1 > .out)
    s=$?
    mapfile -t after < website/state.txt; mapfile -t o < .out; mapfile -t e <<< "$e"
    echo "$1|${2-}|$s|${after[*]}|${o[*]}|${e[*]}"
  }
  try open close; try open closed; try closed state; try closed opened; try closed
  echo closed > website/state.txt' seconds=15 run_script shop.sh open
mapfile -t records <<<"$out"
mapfile -t after < "$sandbox/website/state.txt"
opened="closed|open|$status|${after[*]}|${records[5]-}|${err//$'\n'/ }"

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
known "$opened" open "The shop is open."
known "${records[0]}" closed "The shop is closed."
known "${records[1]}" closed "The shop is closed."
known "${records[2]}" closed closed
unknown "${records[3]}"
unknown "${records[4]}"
pass "The shop does what it's told, and nothing else."
