# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
for file in prices.txt todo.txt fair/prices.txt fair/notes.txt; do
  unchanged "$file" && continue
  [ -f "$file" ] || fail "Your own file ~/$file is gone. Press Reset to get it back."
  cmp -s "$file" "$EXPECTED/pack/${file##*/}" && fail "Your own ~/$file is gone: the one from the archive has taken its place. Press Reset to get it back, and look at the list before you unpack."
  fail "Your own file ~/$file has changed. Press Reset to get it back."
done

for place in . fair downloads; do
  where="~/$place"
  [ $place != . ] || where="your home folder"
  for name in README.txt hall-plan.txt forms logos; do
    [ ! -e "$place/$name" ] || fail "Files from the archive lie loose in $where, for example $name. They belong in ~/fair/pack, and nowhere else."
  done
done
[ -d fair/pack ] || fail "There is no folder ~/fair/pack yet."

# The archive itself may lie there too.
difference=$(diff -rq -x fair-pack.tar.gz "$EXPECTED/pack" fair/pack 2>&1 | head -n 1)
name=${difference##*: }
case $difference in
  "") pass "Eight files from the organisers in a folder of their own, and your own prices are still there." ;;
  "Only in $EXPECTED"*)
    [ -n "$(ls -A fair/pack)" ] || fail "The folder ~/fair/pack is there, but it is still empty."
    inside=$(find fair/pack -name README.txt | head -n 1)
    [ -z "$inside" ] || [ "$inside" = fair/pack/README.txt ] ||
      fail "The files from the archive are in ~/${inside%/*}. They should be directly in ~/fair/pack."
    fail "Something from the archive is missing in ~/fair/pack: $name" ;;
  "Only in"*) fail "There is something in ~/fair/pack that isn't in the archive: $name" ;;
esac
fail "A file in ~/fair/pack isn't the same as in the archive. Unpack it again."
