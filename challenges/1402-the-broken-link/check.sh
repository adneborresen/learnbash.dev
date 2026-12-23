# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
diff -rq --no-dereference "$EXPECTED/studio" studio > /dev/null 2>&1 ||
  fail "~/studio has changed. The pictures should stay where Noor has put them. Press Reset to get everything back, and change only the links."

pictures=website/pictures
while read -r link picture; do
  [ -L "$pictures/$link" ] || fail "~/$pictures/$link was one of the links that worked, and now it isn't a link any more. Press Reset to get it back."
  [ "$pictures/$link" -ef "studio/$picture" ] || fail "~/$pictures/$link worked before, but now it leads somewhere else. Press Reset to get it back."
done < "$EXPECTED/healthy"

broken=0
while read -r link picture; do
  if [ ! -L "$pictures/$link" ]; then
    [ -e "$pictures/$link" ] || fail "~/$pictures/$link is gone. The website needs a link with this name, to the same picture as before."
    fail "~/$pictures/$link is a file of its own now, not a link. The website should show the picture that is in the studio."
  fi
  if [ ! -e "$pictures/$link" ]; then
    broken=$((broken + 1)) example=$link
  elif ! [ "$pictures/$link" -ef "studio/$picture" ]; then
    fail "~/$pictures/$link leads to another picture than before: $(readlink "$pictures/$link"). It used to be ${picture##*/}."
  fi
done < "$EXPECTED/broken"
((broken == 0)) || fail "Links that still lead nowhere: $broken of 3, for example ~/$pictures/$example. It leads to: $(readlink "$pictures/$example")"
pass "All 14 frames show their picture again, and the studio is as tidy as before."
