# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged parcels.txt || fail "~/parcels.txt has changed. Press Reset to get it back; only ~/parcels.sh needs a change."
need_script parcels.sh executable

prepare='printf "%s\n" "30771;;Amina Yusuf Ali;Porto" "30772;Cafe Luna;Marco Bianchi;Rio de Janeiro" "30773;;Yuna Park;New York" > parcels.txt' \
  seconds=20 run_script parcels.sh
way="your parcel is on its way."
want=("30771 to Porto (private): Hello Amina, $way" "30772 to Rio de Janeiro (Cafe Luna): Hello Marco, $way" "30773 to New York (private): Hello Yuna, $way")
[ -n "$out" ] || fail "With three other parcels in the file, the script prints nothing.${err:+ Bash says: ${err%%$'\n'*}}"
mapfile -t got <<<"$out"
[ "${got[0]}" != "30771 to Porto (private): Hello Amina Yusuf Ali, $way" ] ||
  fail "The fields are right now, but the greeting uses the whole name: Hello Amina Yusuf Ali. The second read splits at ; as well, so the new separator applies to more than the first one."
for i in 0 1 2; do
  [ "${got[i]-}" = "${want[i]}" ] ||
    fail "With other parcels in the file, line $((i + 1)) should be: ${want[i]}  It is: ${got[i]:-empty}${err:+  Bash says: ${err%%$'\n'*}}"
done
[ "${#got[@]}" = 3 ] || fail "For three parcels there should be three lines. After them came: ${got[3]:-an empty line}"
pass "Every field in its place, even the empty ones."
