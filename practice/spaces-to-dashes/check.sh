# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
expected=$EXPECTED/manuals
cd "$LEARNER_HOME/manuals" 2> /dev/null || fail "The folder ~/manuals is gone. Press Reset to get it back."
diff -r . "$expected" > /dev/null && pass "Six files renamed, and nothing else touched. The links can stay in one piece."

[ -d "old versions" ] || fail "The folder \"old versions\" should keep its name. Only files get a new one."
diff -r "old versions" "$expected/old versions" > /dev/null || fail "Something in the folder \"old versions\" has changed. It should stay as it was."
shopt -s nullglob dotglob
left=() total=0
for name in *; do
  [ -f "$name" ] || continue
  total=$((total + 1))
  [[ $name != *" "* ]] || left+=("$name")
done
[ "${#left[@]}" != 6 ] || [ "$total" != 8 ] || fail "All six names with spaces are still the same."
[ "$total" = 8 ] || fail "There were 8 files in ~/manuals, now there are $total."
[ "${#left[@]}" = 0 ] || fail "Names that still have a space in them: ${#left[@]}, for example: ${left[0]}"
for name in *; do
  [ -e "$expected/$name" ] || fail "This name isn't right: $name  Every space should be a dash, and the rest as before."
done
fail "The names are right, but a file doesn't have the contents it had before. Press Reset and try again."
