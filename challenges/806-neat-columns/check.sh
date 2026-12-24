# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged stock.txt || fail "~/stock.txt has changed. Press Reset to get it back; only ~/stock-list.sh needs a change."
need_script stock-list.sh executable

prepare='printf "%s\n" "7 Soap" "10300 Paper cup 100% paper" "82 Folding chair, oak" "0 Rug" > stock.txt' seconds=20 run_script stock-list.sh
IFS= read -r -d '' want <<'EOF'
Product              Stock
Soap                     7
Paper cup 100% paper 10300
Folding chair, oak      82
Rug                      0
EOF
mapfile -t want <<<"${want%$'\n'}"
mapfile -t lines <<<"$out"
complaint=${err%%$'\n'*} complaint=${complaint#*stock-list.sh: }
# Where only the spaces differ, each one is shown as a dot: a web page would
# show several spaces as one, and its letters aren't all equally wide.
mismatch() { # mismatch PLACE EXPECTED ACTUAL
  local a b
  read -r -a a <<<"$2"
  read -r -a b <<<"$3"
  if [ "${a[*]}" = "${b[*]}" ]; then
    fail "$1 has the right text, but not the right spaces. With a · for each space, it should be: ${2// /·}  It is: ${3// /·}"
  fi
  [ -n "$3" ] || fail "$1 should be \"$2\". It is empty.${complaint:+  Bash says: $complaint}"
  fail "$1 should be \"$2\". It is \"$3\".${complaint:+  Bash says: $complaint}"
}
for i in "${!want[@]}"; do
  line=${lines[i]-}
  while [ "$line" != "${line%[ $'\r']}" ]; do line=${line%?}; done
  [ "$line" != "${want[i]}" ] || continue
  if [ "$i" = 0 ]; then place="The title line"; else place="With another list, the line for ${want[i]%%  *}"; fi
  [ "$i" != 2 ] || place="With another list, the line for Paper cup 100% paper"
  mismatch "$place" "${want[i]}" "${lines[i]-}"
done
[ "${#lines[@]}" = 5 ] || fail "The list has 4 products, so there should be 5 lines with the title. There are ${#lines[@]}."
pass "Two straight columns. Nobody will take 1250 for 125 again."
