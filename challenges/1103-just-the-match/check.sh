# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/photos.txt wanted=$EXPECTED/photos.txt
unchanged page.html || fail "~/page.html has changed. Press Reset to get it back, and save the names as ~/photos.txt."
[ -e "$file" ] || fail "There is no ~/photos.txt yet."
[ -f "$file" ] || fail "~/photos.txt should be a file."
[ -s "$file" ] || fail "~/photos.txt is empty: nothing in the page fitted the pattern."
sort "$file" > "$EXPECTED/found.txt"
cmp -s "$EXPECTED/found.txt" "$wanted" && pass "$(grep -c . "$wanted") photos, each named once. Olena can start moving them."

other=$(grep -vxFf "$wanted" "$file" | head -n 1)
case $other in
  '') ! grep -q '^$' "$file" || fail "~/photos.txt has an empty line in it. It should have one name on each line." ;;
  *[\<\>]*) fail "~/photos.txt has more than names in it. One of its lines begins with: ${other:0:40}" ;;
  .jpg) fail "~/photos.txt has a line with only .jpg. That comes from the note at the bottom of the page. A name has at least one character before the dot." ;;
  *=jpg) fail "~/photos.txt has the line $other, which isn't a photo. There is no dot in it. Does the dot in your pattern stand for any character?" ;;
  *.png) fail "~/photos.txt has $other in it. Only the .jpg photos are wanted." ;;
  */*.jpg) fail "~/photos.txt should have only the names. This line has a folder in front: $other" ;;
  jpg) fail "~/photos.txt has lines with only jpg. The pattern has to describe the whole name, from its first character." ;;
  *)
    grep -qF -- "$other" "$wanted" && fail "~/photos.txt has $other in it. That is only a part of a photo's name."
    fail "~/photos.txt has a line that isn't the name of a photo: ${other:0:60}" ;;
esac
found=$(sort -u "$file" | grep -c .) total=$(grep -c . "$wanted")
[ "$found" = "$total" ] || fail "~/photos.txt has $found of the $total names. One that is missing: $(grep -vxFf "$file" "$wanted" | head -n 1)"
fail "All names are there, but some more than once, for example $(uniq -d "$EXPECTED/found.txt" | head -n 1)."
