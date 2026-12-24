# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
lists=$LEARNER_HOME/lists
shopt -s nullglob dotglob
for who in kofi mei; do
  [ -d "$lists/$who" ] || fail "The folder ~/lists/$who is gone. Press Reset to start again."
done

declare -A owner=()
for n in 1 2 3 5 6 8 9; do owner[aisle-$n.txt]=kofi; done
for r in B D E; do owner[rack-$r.txt]=mei; done

# First what was moved too far, then what is missing.
declare -A arrived=([kofi]=0 [mei]=0)
for who in kofi mei; do
  extra=()
  for file in "$lists/$who"/*; do
    name=${file##*/}
    if [ "${owner[$name]-}" = "$who" ]; then arrived[$who]=$((arrived[$who] + 1)); else extra+=("$name"); fi
  done
  ((${#extra[@]} == 0)) && continue
  list="${extra[*]:0:3}"
  ((${#extra[@]} > 3)) && list+=" and $((${#extra[@]} - 3)) more"
  fail "The folder $who has files that don't belong there: $list"
done

for file in "$EXPECTED"/lists/*.txt; do
  name=${file##*/}
  who=${owner[$name]-}
  [ -n "$who" ] || [ -e "$lists/$name" ] || fail "$name should stay in ~/lists, but it isn't there any more. Press Reset to get it back."
done
((arrived[kofi] == 7)) || fail "Kofi has ${arrived[kofi]} of his 7 aisle lists."
((arrived[mei] == 3)) || fail "Kofi's folder is right. Mei has ${arrived[mei]} of her 3 rack lists."
moved=() originals=()
for name in "${!owner[@]}"; do
  [ -e "$lists/$name" ] && fail "$name is in the folder ${owner[$name]}, but also still in ~/lists. Move the lists instead of copying them."
  moved+=("$lists/${owner[$name]}/$name") originals+=("$EXPECTED/lists/$name")
done
[ "$(cat "${moved[@]}")" = "$(cat "${originals[@]}")" ] || fail "The right lists were moved, but the text in one of them changed. Press Reset and move them again."
pass "Kofi has 7 aisles, Mei has 3 racks, and everything else stayed in place."
