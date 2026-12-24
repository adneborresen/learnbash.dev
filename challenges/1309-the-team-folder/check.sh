# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd /srv/routes 2> /dev/null || fail "The folder /srv/routes is gone. Press Reset to get it back."
notes=(bridge.txt harbour.txt "hill road.txt" mill-lane.txt)
cat -- "${notes[@]}" 2> /dev/null | cmp -s - "$EXPECTED/notes" || fail "A note in /srv/routes has changed or is missing. Press Reset to get it back."

read -r number letters group < <(stat -c '%a %A %G' .)
[ "$group" = drivers ] || fail "The folder /srv/routes belongs to the group $group now. It should still belong to drivers."
((8#$number % 8 == 0)) || fail "/srv/routes is $letters now, so people who aren't drivers get in as well. The last three letters should be ---."
(((8#$number & 8#070) == 8#070)) || fail "/srv/routes is $letters now. The group needs r, w and x, so that the drivers can use the folder."

# Create a folder and a note in it, and look at what group they get.
rm -rf .check-new
mkdir .check-new && : > .check-new/note
new=$(stat -c %G .check-new/note)
rm -rf .check-new
others=$(find . ! -group drivers -printf '%P (group %g)\n' -quit)
if [ "$new" != drivers ]; then
  [ -z "$others" ] || fail "New files in /srv/routes don't get the group drivers yet, and some that are there don't have it either: $others."
  fail "The notes of today belong to the group drivers. But a new one would get the main group of its writer again, and Pilar would have to come back tomorrow."
fi
[ -z "$others" ] || fail "New files get the group drivers by themselves now. One that was there before still has another group: $others."
pass "Every new note belongs to drivers by itself, and the old ones do too. Pilar can go home on time."
