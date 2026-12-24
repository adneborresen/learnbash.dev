# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged stock.txt || fail "~/stock.txt has changed. Press Reset to get it back; only ~/stock-report.sh is needed."
need_script stock-report.sh executable

# One run for two requests: some items unknown, then everything found.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='printf "%s\n" "Oak board;60;18.90" "Salad bowl, large;3;31.00" "Fork;;2.10" "Wine glass;1036;4.25" "Salad bowl;14;22.40" > stock.txt
  ./stock-report.sh "Wine glass" Oak Fork "Salad bowl" Plate "Big jug"; echo "@$?"' \
  seconds=20 run_script stock-report.sh "Oak board"
first=${out%%@*} rest=${out#*@}
first_status=${rest%%$'\n'*} second=""
[[ $rest != *$'\n'* ]] || second=${rest#*$'\n'}
note=${err:+  The error output says: ${err%%$'\n'*}}

# Where only the spaces differ, each one is shown as a dot: a web page would
# show several spaces as one, and its letters aren't all equally wide.
mismatch() { # mismatch PLACE EXPECTED ACTUAL
  local a b
  read -r -a a <<<"$2"
  read -r -a b <<<"$3"
  if [ "${a[*]}" = "${b[*]}" ]; then
    fail "$1 has the right text, but not the right spaces. With a · for each space, it should be: ${2// /·}  It is: ${3// /·}"
  fi
  [ -n "$3" ] || fail "$1 should be \"$2\". It is empty.$note"
  fail "$1 should be \"$2\". It is \"$3\".$note"
}
want=("Wine glass            1036" "Fork                     0" "Salad bowl              14" "Total value: 4716.60 EUR"
  "Not in the list: 3" "- Oak" "- Plate" "- Big jug")
about=("the first item" "an item with an empty number in the list" "an item with a space in its name" "the total value"
  "the number of unknown items" "an unknown item, although \"Oak board\" is in the list" "the second unknown item" "the third unknown item")
mapfile -t got <<<"${first%$'\n'}"
for i in "${!want[@]}"; do
  [ "${got[i]-}" = "${want[i]}" ] ||
    mismatch "A request for 6 items, 3 of them unknown: line $((i + 1)), ${about[i]}," "${want[i]}" "${got[i]-}"
done
[ "${#got[@]}" = 8 ] || fail "A request for 6 items, 3 of them unknown, should give 8 lines. After them came: ${got[8]:-an empty line}"
[ "$first_status" = 1 ] || fail "The report is right. With 3 unknown items, the exit status should be 1. It was $first_status."

want=("Oak board               60" "Total value: 1134.00 EUR")
mapfile -t got <<<"$second"
for i in 0 1; do
  [ "${got[i]-}" = "${want[i]}" ] || mismatch "A request for one item, 60 pieces at 18.90: line $((i + 1))" "${want[i]}" "${got[i]-}"
done
[ "${#got[@]}" = 2 ] || fail "If every item was found, the report should end after the total value. After it came: ${got[2]:-an empty line}"
[ "$status" = 0 ] || fail "If every item was found, the exit status should be 0. It was $status."
pass "Known, unknown and sold out: Elif has her answer in one command."
