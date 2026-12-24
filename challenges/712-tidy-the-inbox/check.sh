# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script tidy.sh executable

complaint() {
  local line=${err%%$'\n'*}
  printf '%s' "${line:+  The first error message: ${line#*tidy.sh: }}"
}
holds() { [ -f "$sandbox/$1" ] && [ "$(<"$sandbox/$1")" = "$2" ]; }

# The check fills the folders itself. "scan.pdf" is taken twice, "blue mug.jpg" once.
prepare='rm -rf inbox documents pictures; mkdir inbox documents pictures
  echo old > moved.txt; echo first > documents/scan.pdf; echo second > documents/scan-2.pdf; echo first > "pictures/blue mug.jpg"
  echo newscan > inbox/scan.pdf; echo offer > "inbox/offer, 12 pages.pdf"; echo newphoto > "inbox/blue mug.jpg"; echo mug > "inbox/blue mug.png"
  echo stay > "inbox/my notes.txt"; echo stay > inbox/pdf-list.md' seconds=15 run_script tidy.sh

for old in "documents/scan.pdf first" "documents/scan-2.pdf second" "pictures/blue mug.jpg first"; do
  path=${old% *}
  holds "$path" "${old##* }" || fail "A file got lost: ~/$path was already there before the run, and now it has been replaced."
done
for stay in "my notes.txt" pdf-list.md; do
  holds "inbox/$stay" stay || fail "\"$stay\" isn't a .pdf, .jpg or .png file, so it should stay in ~/inbox. It's gone from there."
done
for move in "offer, 12 pages.pdf|documents/offer, 12 pages.pdf|offer" "blue mug.png|pictures/blue mug.png|mug" \
  "blue mug.jpg|pictures/blue mug-2.jpg|newphoto" "scan.pdf|documents/scan-3.pdf|newscan"; do
  IFS='|' read -r name path text <<<"$move"
  if holds "$path" "$text"; then
    [ ! -e "$sandbox/inbox/$name" ] || fail "\"$name\" is in ~/${path%/*} now, but also still in ~/inbox. It should be moved, not copied."
    continue
  fi
  [ ! -f "$sandbox/inbox/$name" ] || fail "\"$name\" is still in ~/inbox. It should have moved to ~/$path.$(complaint)"
  for found in "$sandbox"/{documents,pictures}/*; do
    [ -f "$found" ] && [ "$(<"$found")" = "$text" ] && [ ! -e "$sandbox/$path" ] &&
      fail "\"$name\" should become ~/$path. It has become ~/${found#"$sandbox/"}"
  done
  fail "\"$name\" from the inbox should be ~/$path now. It isn't there.$(complaint)"
done

list=$(sort "$sandbox/moved.txt" 2> /dev/null)
want=$'blue mug.jpg -> pictures/blue mug-2.jpg\nblue mug.png -> pictures/blue mug.png\noffer, 12 pages.pdf -> documents/offer, 12 pages.pdf\nscan.pdf -> documents/scan-3.pdf'
if [ "$list" != "$want" ]; then
  [ -n "$list" ] || fail "All files are in the right place, but ~/moved.txt is empty or missing."
  [[ $'\n'$list$'\n' != *$'\n'old$'\n'* ]] || fail "All files are in the right place. But ~/moved.txt still has a line from before. It should only tell about this run."
  while IFS= read -r line; do
    [[ $'\n'$list$'\n' == *$'\n'"$line"$'\n'* ]] || fail "All files are in the right place. ~/moved.txt should have the line: $line  It says: ${list//$'\n'/, }"
  done <<<"$want"
  fail "All files are in the right place, but ~/moved.txt has more than the 4 lines about them: ${list//$'\n'/, }"
fi
[ "$out" = "Moved: 4" ] || fail "The files and ~/moved.txt are right. On the screen there should only be: Moved: 4  There is: ${out//$'\n'/, }"
[ -z "$err" ] || fail "All 4 files were moved, but there is an error message.$(complaint)"

# An empty inbox.
prepare='rm -rf inbox documents pictures; mkdir inbox documents pictures; echo old > moved.txt' seconds=12 run_script tidy.sh
[ "$out" = "Moved: 0" ] || fail "It works with a full inbox. With an empty one, the script should print: Moved: 0  It printed: ${out//$'\n'/, }$(complaint)"
[ -z "$err" ] || fail "It works with a full inbox. With an empty one, there is an error message.$(complaint)"
[ ! -s "$sandbox/moved.txt" ] || fail "It works with a full inbox. With an empty one, ~/moved.txt should be empty. It says: $(head -n 1 "$sandbox/moved.txt")"
pass "Everything is in its place, nothing was replaced, and the list says where it went."
