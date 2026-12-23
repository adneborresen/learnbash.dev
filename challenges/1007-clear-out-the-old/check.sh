# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
[ -d camera ] ||
  fail "The whole folder ~/camera is gone. find works from left to right, so it deletes before it looks at what comes later. Press Reset to get everything back."
cd camera || exit 1

gone=()
for file in README.txt entrance/camera.conf yard/camera.conf yard/service-report.txt; do
  [ -f "$file" ] || gone+=("$file")
done
((${#gone[@]} == 0)) || fail "Something was deleted that isn't a picture: ${gone[0]}. Press Reset to get it back, and look at the list before you delete."

recent=0 all=0
while IFS= read -r file; do
  all=$((all + 1))
  if [ -f "$file" ]; then recent=$((recent + 1)); fi
done < "$EXPECTED/new"
old=0
while IFS= read -r file; do
  if [ -f "$file" ]; then old=$((old + 1)) example=$file; fi
done < "$EXPECTED/old"

((recent + old > 0)) || fail "All the pictures are gone, also the newer ones. Press Reset to get them back."
((recent > 0 || old < 10)) || fail "It is the wrong way round: the newer pictures are gone, and the 10 old ones are still there. Press Reset to get them back."
((recent == all)) || fail "$((all - recent)) of the $all newer pictures are gone too. Press Reset to get them back, and look at the dates in the list before you delete."
((old < 10)) || fail "All 10 pictures that are older than 30 days are still there."
((old == 0)) || fail "$((10 - old)) of the 10 old pictures are deleted. Still there, for example: $example"
pass "10 old pictures deleted. The sign at the entrance tells the truth again."
