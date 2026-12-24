# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME/photos" 2> /dev/null || fail "The folder ~/photos is gone. Press Reset to get it back."
declare -A name_of
total=0
shopt -s nullglob dotglob
for file in *; do
  [ -f "$file" ] || fail "There is something in ~/photos that isn't a photo: $file"
  number=""
  read -r _ number < "$file"
  # Another file, such as a list of the names, does no harm.
  [[ $number = [01][0-9] ]] || continue
  total=$((total + 1))
  name_of[$number]=$file
done
[ "$total" -ge 12 ] || fail "$total of the 12 photos are left. The others were replaced by a photo that got their name. Press Reset to get them back."
[ "$total/${#name_of[@]}" = 12/12 ] || fail "~/photos has $total files with ${#name_of[@]} different photos in them. There should be the 12 photos from the beginning, once each."

# is NUMBER NAME...: the photo has (one of) these names.
is() {
  local number=$1 name
  shift
  for name in "$@"; do [ "${name_of[$number]-}" != "$name" ] || return 0; done
  return 1
}
renamed=(01 img_0412.jpg 02 img_0413.jpg 03 "blue mug.jpg" 04 "blue mug 2.jpg" 07 tray.png
  08 "tea-pot (side view).jpeg" 11 teacup.jpg 12 bowl)
for ((i = 0; i < ${#renamed[@]}; i += 2)); do
  is "${renamed[i]}" "${renamed[i + 1]}" || fail "There should be a photo called: ${renamed[i + 1]}  Its name is now: ${name_of[${renamed[i]}]}"
done
{ is 05 Kettle.jpg && is 06 kettle.jpg; } || fail "Kettle.jpg and kettle.jpg are two different photos. Both should keep their names, but now they are: ${name_of[05]} and ${name_of[06]}"
if { is 09 cup.jpg && is 10 CUP.JPG; } || { is 09 Cup.jpg && is 10 cup.jpg; }; then
  pass "Lower case wherever the name was free, and all 12 photos are still there."
fi
fail "Of the photos Cup.jpg and CUP.JPG, one can become cup.jpg, and the other keeps its name. Now they are: ${name_of[09]} and ${name_of[10]}"
