# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script keep executable

# One run for all cases, in a folder of its own files. Case N leaves its output in .N.out, .N.err and .N.status.
today=$(date +%F)
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf stock "old plans"; mkdir stock "old plans"; echo first > "stock/tea list.txt"; echo spring > "old plans/spring.txt"
  n=0
  try() { n=$((n + 1)); ./keep "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try "stock/tea list.txt"
  ls stock > .list; echo second > "stock/tea list.txt"
  try "stock/tea list.txt"
  try "old plans/spring.txt"
  try stock/coffee.txt' seconds=20 run_script keep
none=$status none_out=$out none_err=$err
[ "$(date +%F)" = "$today" ] || fail "It has just become midnight, and the date changed during the check. Press Check again."
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }
in_folder() { (cd "$sandbox/$1" 2> /dev/null && shopt -s nullglob && files=(*) && IFS=/ && there="${files[*]}" && echo "${there//\// + }"); }
error() { [ -z "$err" ] || echo "  On the error output: ${err%%$'\n'*}"; }

copies() { # copies CASE FILE CONTENTS
  local copy="$2.$today"
  load "$1"
  if [ ! -f "$sandbox/$copy" ]; then
    [ ! -f "$sandbox/${copy##*/}" ] || fail "./keep \"$2\" puts the copy into the home folder. It belongs next to the original, as $copy"
    fail "After ./keep \"$2\" there should be a file $copy. The folder contains: $(in_folder "${2%/*}")$(error)"
  fi
  [ -f "$sandbox/$2" ] || fail "./keep \"$2\" makes $copy, but the original is gone. It should stay."
  [ "$(< "$sandbox/$copy")" = "$3" ] || fail "$copy should have the same contents as the original."
  [ "$out" = "$copy" ] || fail "./keep \"$2\" should print the name of the copy: $copy  It printed: ${out:-nothing}"
  [ "$status" = 0 ] || fail "./keep \"$2\" makes the copy, but ends with exit status $status instead of 0."
}
refuses() { # refuses HOW STATUS OUT ERR
  [ -z "$3" ] || fail "$1, nothing should come out on the normal output. This did: ${3%%$'\n'*}"
  [ -n "$4" ] || fail "$1, the script says nothing. There should be a message on the error output."
  [ "$2" = 1 ] || fail "$1, the exit status should be 1. It was $2."
}
grep -qs second "$sandbox/stock/tea list.txt.$today" &&
  fail "The second ./keep \"stock/tea list.txt\" of the day overwrote the first copy. The older copy should stay."
copies 1 "stock/tea list.txt" first
load 2
refuses "If today's copy is already there" "$status" "$out" "$err"
[ ! -e "$sandbox/stock/coffee.txt.$today" ] || fail "There is no file stock/coffee.txt, but ./keep stock/coffee.txt made a new file: coffee.txt.$today"
[ "$(in_folder stock)" = "tea list.txt + tea list.txt.$today" ] ||
  fail "At the end, the folder stock should have two files, \"tea list.txt\" and today's copy. It has: $(in_folder stock)"
copies 3 "old plans/spring.txt" spring
load 4
refuses "If the file doesn't exist" "$status" "$out" "$err"
refuses "Without a name" "$none" "$none_out" "$none_err"
pass "A copy with a date, next to the original, and no way to lose the first one."
