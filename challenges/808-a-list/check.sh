# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script closing-round.sh executable

# compare WHO ROOM...: is $out the checklist for these rooms?
compare() {
  local who=$1 i want got note
  shift
  want=("Rooms to check: $#" "${@/#/[ ] }")
  mapfile -t got <<<"$out"
  for i in "${!want[@]}"; do
    [ "${got[i]-}" != "${want[i]}" ] || continue
    note=""
    [ -z "$err" ] || note="  Bash says: ${err%%$'\n'*}"
    [ "${got[i]-}" != "[ ] Cold" ] || note="  A name was split at its space."
    fail "$who line $((i + 1)) should be: ${want[i]}  It is: ${got[i]:-empty}$note"
  done
  [ "${#got[@]}" = "${#want[@]}" ] || fail "$who there should be ${#want[@]} lines. There are ${#got[@]}, and the last one is: ${got[-1]}"
}
run_script closing-round.sh
compare "In the output of ./closing-round.sh," Kitchen "Cold store" "Loading bay" Office

# The same script with one more room at the beginning of its list.
code=$(< "$LEARNER_HOME/closing-round.sh")
list=$'(^|\n)[ \t]*((declare|typeset|local|readonly|export)( -[a-zA-Z]+)* )?rooms\\+?=\\('
[[ $code =~ $list ]] || fail "The output is right. Now the rooms should come from an array called rooms, so that the check can add one. It finds no line that begins with: rooms=("
printf '%s\n' "${code/"${BASH_REMATCH[0]}"/"${BASH_REMATCH[0]}\"Wine cellar\" "}" > "$sandbox/closing-round.sh"
run_script --again closing-round.sh
compare "With one more room in the array, \"Wine cellar\"," "Wine cellar" Kitchen "Cold store" "Loading bay" Office
pass "Four rooms, four lines, and a list that can grow."
