# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged sideboard.txt bunk-bed.txt || fail "One of the two lists has changed. Press Reset to get them back; only ~/box-labels.sh needs a change."
need_script box-labels.sh executable

want=("Table top" "4 legs  (oak)" "Drawers, 2 * 40 cm" "Handles" "Glue, screws and a key")
prepare='printf "Table top\n4 legs  (oak)\nDrawers, 2 * 40 cm\nHandles\nGlue, screws and a key" > "new desk.txt"' \
  run_script box-labels.sh "new desk.txt"
[ -n "$out" ] || fail "For a list of 5 boxes, the script prints no labels.${err:+ Bash says: ${err%%$'\n'*}}"
mapfile -t got <<<"$out"
[ -n "${got[1]-}" ] || [ "${#got[@]}" -lt 3 ] ||
  fail "There is an empty line after the first label, so every item still has its line break. mapfile can leave it out."
[[ $out != "Box 1 of 4: "* ]] || fail "The list has 5 lines, but the script found 4. The last one has no line break at its end. It counts, too."
for i in "${!want[@]}"; do
  line="Box $((i + 1)) of 5: ${want[i]}"
  [ "${got[i]-}" = "$line" ] ||
    fail "For a list with 5 lines, label $((i + 1)) should be: $line  It is: ${got[i]:-missing}${err:+  Bash says: ${err%%$'\n'*}}"
done
[ "${#got[@]}" = 5 ] || fail "For a list with 5 lines there should be 5 labels. After them came: ${got[5]:-an empty line}"
pass "One line, one box, one label."
