# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
list=$LEARNER_HOME/to-translate.txt
[ -f "$list" ] || fail "There is no ~/to-translate.txt yet."
[ -s "$list" ] || fail "~/to-translate.txt is empty. Run your find without the arrow first, to see what it prints."

# The paths as seen from ~/texts, sorted.
sed -E 's#^(/home/learner|~|\.)/##; s#^\./##; s#^texts/##; /^$/d' "$list" | sort > "$EXPECTED/found"
cd "$LEARNER_HOME/texts" || fail "The folder ~/texts is gone. Press Reset to get it back."
twice=$(uniq -d "$EXPECTED/found" | head -n 1)
[ -z "$twice" ] || fail "~/to-translate.txt has more than one line for $twice. The agency would charge for it twice."

archived=() drafts=()
while IFS= read -r file; do
  if [ "$file" = texts ] || [ -d "$file" ]; then fail "~/to-translate.txt has a folder in it: $file. Only the texts are wanted."; fi
  [ -f "$file" ] || fail "~/to-translate.txt has a line that isn't the path of a text in ~/texts: $file"
  case $file in
    */archive/*) archived+=("$file") ;;
    *) drafts+=("$file") ;;
  esac
done < <(comm -13 "$EXPECTED/wanted.txt" "$EXPECTED/found")
((${#archived[@]} == 0)) || fail "Files from the archive folders are still in the list: ${#archived[@]}, for example ${archived[0]}"
((${#drafts[@]} == 0)) || fail "The archives are left out. But there are still drafts in the list: ${#drafts[@]}, for example ${drafts[0]}"

mapfile -t missing < <(comm -23 "$EXPECTED/wanted.txt" "$EXPECTED/found")
if ((${#missing[@]} > 0)); then
  [ "${missing[*]}" = about/our-photo-archive.txt ] && fail "11 of 12 texts are in the list. about/our-photo-archive.txt is missing. It isn't in an archive folder, only its name has the word in it."
  fail "$((12 - ${#missing[@]})) of the 12 texts are in the list. Missing, for example: ${missing[0]}"
fi
pass "12 texts for the agency. No drafts, no old pages, and the photo archive is in."
