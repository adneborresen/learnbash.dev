# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged stock.txt || fail "~/stock.txt has changed. Press Reset to get it back; only ~/stock-list.sh needs a change."
need_script stock-list.sh executable

prepare='printf "%s\n" "7 Soap" "10300 Paper cup 100% paper" "82 Folding chair, oak" "0 Rug" > stock.txt' run_script stock-list.sh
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
show() { # quotes make spaces at the ends visible
  if [ -n "$1" ]; then printf '"%s"' "$1"; else printf 'empty'; fi
}
for i in "${!want[@]}"; do
  line=${lines[i]-}
  while [ "$line" != "${line%[ $'\r']}" ]; do line=${line%?}; done
  [ "$line" != "${want[i]}" ] || continue
  if [ "$i" = 0 ]; then place="The title line"; else place="With another list, the line for ${want[i]%%  *}"; fi
  [ "$i" != 2 ] || place="With another list, the line for Paper cup 100% paper"
  note=${complaint:+  Bash says: $complaint}
  fail "$place should be $(show "${want[i]}"). It is $(show "${lines[i]-}").$note"
done
[ "${#lines[@]}" = 5 ] || fail "The list has 4 products, so there should be 5 lines with the title. There are ${#lines[@]}."
pass "Two straight columns. Nobody will take 1250 for 125 again."
