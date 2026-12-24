# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
[ -d archive ] || fail "The folder ~/archive is gone. Press Reset to get it back."
[ -d cards ] || fail "The folder ~/cards is gone. The previews and the notes in it should stay. Press Reset to get them back."

for year in 2024 2025 2026; do
  [ ! -f archive/$year ] || fail "~/archive/$year is a photo now, not a folder. The folder wasn't there, so mv took $year for the photo's new name. Press Reset to start again."
done

# Where is each photo now? The number inside tells which one it is.
declare -A in_cards=() in_archive=()
previews=0 texts=0 stray=""
while IFS= read -r -d '' path && IFS= read -r line; do
  case $line in
    'photo '*) if [[ $path == cards/* ]]; then in_cards[${line#* }]=$path; else in_archive[${line#* }]=$path; fi ;;
    'preview '*) if [[ $path == cards/*/previews/* ]]; then previews=$((previews + 1)); else stray=$path; fi ;;
    'On the photo of the team dinner'*) if [[ $path == "cards/Ngozi's phone/2024-12-13 who is who.txt" ]]; then texts=$((texts + 1)); else stray=$path; fi ;;
    'Card is nearly full.') if [[ $path == "cards/camera 2/DCIM/note.txt" ]]; then texts=$((texts + 1)); else stray=$path; fi ;;
  esac
done < <(grep -rZ '' archive cards)

copied=0 lost=() left=() years=() names=()
while IFS=$'\t' read -r number original; do
  path=${in_archive[$number]-} name=${original##*/}
  if [ -n "${in_cards[$number]-}" ]; then
    left+=("${in_cards[$number]#cards/}")
    [ -z "$path" ] || copied=$((copied + 1))
    continue
  fi
  case $path in
    '') lost+=("${original#cards/}") ;;
    archive/"${name:0:4}"/*)
      now=${path##*/}
      if [[ $path != archive/*/*/* && ${now:0:10} == "${name:0:10}" && ${now,,} == *.jpg ]]; then continue; fi
      names+=("${path#archive/}") ;;
    *) years+=("$path") ;;
  esac
done < "$EXPECTED/photos"

if ((${#lost[@]} > 0)); then
  fail "Photos are lost: ${#lost[@]}, for example \"${lost[0]}\". Another photo with the same name has taken its place. Press Reset to get them all back."
fi
[ -z "$stray" ] || fail "Something was moved that isn't one of the photos: \"$stray\". Previews and text files should stay in ~/cards. Press Reset to start again."
if ((previews != $(< "$EXPECTED/previews") || texts != 2)); then
  fail "A preview or a text file is gone from ~/cards. They should stay where they are. Press Reset to get them back."
fi
if ((${#years[@]} > 0)); then
  fail "Not in the folder of its year: \"${years[0]}\"$( ((${#years[@]} > 1)) && echo ", and $((${#years[@]} - 1)) more"). The year is at the beginning of the name."
fi
((copied == 0)) || fail "Photos are in the archive, but also still in ~/cards: $copied. Move them instead of copying."
((${#left[@]} < 27)) || fail "All 27 photos are still in ~/cards."
((${#left[@]} == 0)) || fail "$((27 - ${#left[@]})) of 27 photos are in the archive. Still in ~/cards, for example: \"${left[0]}\""
((${#names[@]} == 0)) || fail "All photos are in the right year, but this one should lie directly in the folder, with a name that begins with its date and ends in .jpg: \"${names[0]}\""
pass "27 photos moved, 31 in the archive, each in its year and none lost. Now for the party."
