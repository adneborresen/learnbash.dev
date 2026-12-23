# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
[ -d pictures ] || fail "There is no folder ~/pictures any more. Press Reset to start again."
[ -d downloads ] || fail "There is no folder ~/downloads any more. Press Reset to start again."
if [ -z "$(diff -r downloads "$EXPECTED/downloads" 2>&1)" ] && [ -z "$(diff -r pictures "$EXPECTED/pictures" 2>&1)" ]; then
  pass "All 12 pictures have moved, and everything else is still in ~/downloads."
fi
[ -z "$(diff -r downloads/website "$EXPECTED/downloads/website" 2>&1)" ] ||
  fail "The folder ~/downloads/website isn't complete any more. Press Reset, and move only the pictures directly in ~/downloads."

# Every file has one line. Comparing them without starting a program for each is much faster.
same() {
  local a='' b=''
  [ -f "$2" ] && read -r a < "$1" && read -r b < "$2"
  [ -n "$a" ] && [ "$a" = "$b" ]
}

# Something that isn't a picture has gone, or something else has come.
for path in "$EXPECTED/downloads"/*; do
  name=${path##*/}
  [ -d "$path" ] || same "$path" "downloads/$name" ||
    fail "$name isn't a picture by its ending. It should still be in ~/downloads, unchanged."
done
for path in pictures/*; do
  name=${path#pictures/}
  [ "$name" = '*' ] || [ -e "$EXPECTED/pictures/$name" ] || fail "~/pictures has something that doesn't belong there: $name"
done

there=0 missing='' both=''
for path in "$EXPECTED/pictures"/*; do
  name=${path##*/}
  if same "$path" "pictures/$name"; then
    there=$((there + 1))
    [ ! -e "downloads/$name" ] || both=$name
  else
    missing=${missing:-$name}
  fi
done
[ -z "$missing" ] || fail "$there of the 12 pictures are in ~/pictures. Missing, for example: $missing"
[ -z "$both" ] || fail "The pictures have arrived, but they are still in ~/downloads as well, for example $both. Move them instead of copying them."
fail "The pictures have moved, but ~/downloads has something new in it. Remove it, or press Reset."
