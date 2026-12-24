# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged check-prices || fail "~/check-prices has changed. Press Reset to get it back; only ~/import.sh needs a change."
need_script import.sh executable
shopt -s nullglob dotglob
in_tmp=(/tmp/*)

# One run for four imports, each with a folder for temporary files of its own.
# "stopped" is what Ctrl+C or a shutdown does: a signal ends the script while
# check-prices is running.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='mkdir -p lists .t/{good,bad,missing,stopped}; echo "bowl;6.20" > catalogue.txt
  printf "product;price\nrope;9.00\nanchor;55.00\n" > lists/good.txt; cp lists/good.txt lists/stopped.txt
  printf "product;price\nrope;9.00\nanchor\n" > lists/bad.txt
  export real=$PWD/.t/check-prices; cp check-prices $real
  printf "%s\n" "#!/bin/bash" "[ \"\$TMPDIR\" != ~/.t/stopped ] || kill \$PPID" "exec \$real \"\$1\"" > check-prices
  for n in bad missing stopped; do
    TMPDIR=$PWD/.t/$n ./import.sh lists/$n.txt > $n.out 2> $n.err; echo $? > $n.status
  done 2> /dev/null
  cp catalogue.txt before.txt; export TMPDIR=$PWD/.t/good' seconds=15 run_script import.sh lists/good.txt

if [ "$status" != 0 ] || [ "$out" != "Imported: lists/good.txt" ]; then
  err=${err%%$'\n'*} said=${out//$'\n'/ / }
  fail "A good list: the script should print Imported: lists/good.txt and end with 0. It printed: ${said:-nothing}  It ended with $status.${err:+ Bash says: ${err#*import.sh: }}"
fi
[ "$(<"$sandbox/before.txt")" = "bowl;6.20" ] || fail "After a failure, the script used to stop and leave ~/catalogue.txt alone. Now the catalogue changes although the import fails."
[ "$(<"$sandbox/catalogue.txt")" = $'anchor;55.00\nbowl;6.20\nrope;9.00' ] || fail "After importing a good list, ~/catalogue.txt should hold the old and the new products, sorted. It doesn't."

# Scratch folders can also be in /tmp itself, outside the copy: look, then clean up.
elsewhere=()
for file in /tmp/*; do
  [[ " ${in_tmp[*]} " == *" $file "* ]] || { elsewhere+=("$file"); rm -rf "$file"; }
done
# left RUN: that run has left something behind.
left() {
  local found=("$sandbox/.t/$1"/*)
  ((${#found[@]} > 0))
}
! left bad || fail "A list with a missing price: check-prices fails, the script ends there, and its scratch folder is still in /tmp."
! left missing || fail "A list that doesn't exist: tail fails, the script ends there, and its scratch folder is still in /tmp. Is there a way to clean up that doesn't depend on where it ends?"
! left good || fail "It cleans up after a failure. But after a good import, the scratch folder is still in /tmp."
! left stopped || fail "It cleans up after a failure. But if somebody stops the script while check-prices is running, the scratch folder is still in /tmp."
((${#elsewhere[@]} == 0)) || fail "One of four runs has left something in /tmp: ${elsewhere[0]##*/}"

read -r bad < "$sandbox/bad.status"
read -r missing < "$sandbox/missing.status"
if [ "$bad" = 0 ] || [ "$missing" = 0 ]; then
  fail "The script cleans up, but after a failure it ends with status 0 now. Whoever starts it believes that the import worked."
fi
[ "$bad" = 4 ] || fail "The script cleans up. But when check-prices fails with status 4, the script should end with 4 as well, as before. It ends with $bad."
if [ -s "$sandbox/bad.out" ]; then fail "The import of a list with a missing price fails, but the script still prints: $(head -n 1 "$sandbox/bad.out")"; fi
pass "However it ends, nothing stays behind in /tmp."
