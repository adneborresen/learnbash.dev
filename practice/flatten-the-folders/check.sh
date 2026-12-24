# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
wanted=$EXPECTED/album
diff -r "$LEARNER_HOME/camera" "$EXPECTED/camera" > /dev/null ||
  fail "~/camera isn't as it was before. Press Reset to get everything back, and copy the photos instead of moving them."
cd "$LEARNER_HOME/album" 2> /dev/null || fail "The folder ~/album is gone. Press Reset to get it back."
link=$(find . -type l | head -n 1)
[ -z "$link" ] || fail "~/album/${link#./} is only a link to a photo. Copy the photos, so that the album works without ~/camera."
diff -r . "$wanted" > /dev/null && pass "All 11 photos are in one folder, and every name tells where it was taken."

shopt -s nullglob dotglob
total=0 right=0
for name in *; do
  [ ! -d "$name" ] || fail "There is a folder in ~/album: $name  The photos should be directly in ~/album."
  total=$((total + 1))
  [[ $name = *.[jJ][pP][gG] ]] || fail "~/album should have only the photos. This isn't one of them: $name"
  if [ -f "$wanted/$name" ]; then right=$((right + 1)); else other=$name; fi
done
[ "$total" != 0 ] || fail "~/album is still empty."
if [ "$right" = "$total" ] && [ "$total" -lt 11 ]; then
  for photo in "$wanted"/*; do [ -f "${photo##*/}" ] || missing=$photo; done
  fail "~/album has $total of the 11 photos. This one is missing, for example: ~/camera/$(sed 's/^photo taken at: //' "$missing")"
fi
[ "$total" -ge 11 ] || fail "~/album has $total photos, but ~/camera has 11.${other:+ One of the names is $other, is that the one it should have?}"
[ "$right" = 11 ] || fail "$right of the 11 photos have the right name. This one doesn't: ${other-}"
[ "$total" = 11 ] || fail "~/album has $total files. It should have the 11 photos, each one once."
for name in *; do
  cmp -s "$name" "$wanted/$name" || fail "$name isn't the photo with that name. It has: $(head -n 1 "$name")"
done
