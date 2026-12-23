# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script label.sh executable

# One run for all calls. Each output goes into a file: 0.out, 0.err, 0.status, ...
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='n=0
  try() { ./label.sh "$@" > $n.out 2> $n.err; echo $? > $n.status; n=$((n + 1)); }
  try "Fragile  glass"; try -u Mugs; try -n 3 Mugs; try -u -n 2 "Tea  tin"; try -n 2 -u "Tea  tin"
  try -un 2 Mugs; try -x Mugs; try -n' seconds=20 run_script label.sh
echo "$status" > "$sandbox/8.status"
printf '%s' "$out" > "$sandbox/8.out"
printf '%s' "$err" > "$sandbox/8.err"

# load N: the results of that call.
load() {
  out=$(<"$sandbox/$1.out") err=$(<"$sandbox/$1.err") status=$(<"$sandbox/$1.status")
  complaint=${err%%$'\n'*}
}

# prints N CALL EXPECTED [NOTE]
prints() {
  local said
  load "$1"
  if [ "$out" = "$3" ]; then
    [ "$status" = 0 ] || fail "$2 prints the right labels, but ends with status $status instead of 0."
    return
  fi
  said=${out//$'\n'/ }
  fail "$2 should print ${3//$'\n'/ } It printed ${said:-nothing}.${4:+ $4}${complaint:+ On the error output: ${complaint#*label.sh: }}"
}

prints 0 './label.sh "Fragile  glass"' '[ Fragile  glass ]' "Without options it is one label, as written."
prints 1 './label.sh -u Mugs' '[ MUGS ]'
prints 2 './label.sh -n 3 Mugs' $'[ Mugs ]\n[ Mugs ]\n[ Mugs ]'
prints 3 './label.sh -u -n 2 "Tea  tin"' $'[ TEA  TIN ]\n[ TEA  TIN ]' "Each option works alone, but not both together."
prints 4 './label.sh -n 2 -u "Tea  tin"' $'[ TEA  TIN ]\n[ TEA  TIN ]' "The order of the options shouldn't matter."
prints 5 './label.sh -un 2 Mugs' $'[ MUGS ]\n[ MUGS ]' "Two options can share one dash."

for n in 6 7 8; do
  case $n in
    6) call="./label.sh -x Mugs" why="There is no option -x" ;;
    7) call="./label.sh -n" why="-n comes without a number" ;;
    8) call="./label.sh" why="Nothing says what to print" ;;
  esac
  load "$n"
  [ -z "$out" ] || fail "$why, but $call still prints on the normal output: ${out%%$'\n'*}"
  [[ $err == *[Uu]sage:*"label.sh [-u] [-n COPIES] TEXT"* ]] || fail "$why, so $call should print on the error output: Usage: ./label.sh [-u] [-n COPIES] TEXT  It printed: ${err:-nothing}"
  [ "$status" = 2 ] || fail "$why, and $call says how to do it. But it ends with status $status. It should be 2."
done
pass "Options in any order, sensible defaults, and a clear answer to a wrong one."
