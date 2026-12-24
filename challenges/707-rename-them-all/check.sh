# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME/sales" 2>/dev/null || fail "The folder ~/sales isn't there any more. Press Reset to get it back."
shopt -s nullglob
double=(*.txt.csv) old=(*.txt) new=(*.csv)
# Everything that should be there is there, and unchanged. An extra file, such as a script, does no harm.
if [ "${#old[@]}" = 0 ] && [ "${#double[@]}" = 0 ] && ! diff -r "$EXPECTED/sales" . | grep -v '^Only in \.: ' > /dev/null; then
  pass "All 36 files have their new ending, and the others kept their names."
fi

[ "${#double[@]}" = 0 ] || fail "${#double[@]} files now have two endings, such as \"${double[0]}\". Take .txt off before you add .csv. (Reset gives you the old names back.)"
for name in read-me.md about-txt "till 2022-12.txt.old"; do
  [ -f "$name" ] || fail "~/sales had a file called \"$name\". Its name doesn't end in .txt, so it should stay as it was. Press Reset to get it back."
done
if [ "${#old[@]}" -gt 0 ]; then
  [[ ${old[0]} != *.csv* ]] || fail "\"${old[0]}\" has the new ending in the middle of its name. Only the end should change. (Reset gives you the old names back.)"
  [ "${#new[@]}" -lt 36 ] || fail "There are 36 files that end in .csv now, but those that end in .txt are still there as well. Rename them instead of copying."
  [ "${#old[@]}" -gt 1 ] || fail "One file in ~/sales still ends in .txt: \"${old[0]}\""
  fail "${#old[@]} files in ~/sales still end in .txt."
fi
[ ! -f "till 2025-06.csv" ] || fail "\"till 2025-06.txt.new.txt\" is called \"till 2025-06.csv\" now. It lost more than its last .txt. Press Reset to start again."
missing=0
for name in "$EXPECTED"/sales/*.csv; do
  name=${name##*/}
  [ -f "$name" ] || { missing=$((missing + 1)); first=${first:-$name}; }
done
[ "$missing" = 0 ] || {
  for name in till* *; do
    [ -e "$EXPECTED/sales/$name" ] || { odd=$name; break; }
  done
  fail "$missing of 36 files aren't there under their new name. The first one should be \"$first\".${odd:+ There is \"$odd\" instead.}"
}
fail "The names are right, but the contents of a file in ~/sales have changed. Press Reset to start again."
