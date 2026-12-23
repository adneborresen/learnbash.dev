# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script send.sh executable

# The check brings its own photos, so it doesn't matter what is in the home folder now.
# shellcheck disable=SC2016 # runs in the copy of the home folder
fresh='rm -rf outbox; mkdir outbox; for p in kettle.jpg tray.jpg blue.jpg "blue mug.jpg" "mug (2).jpg" cup.jpg pan.jpg; do echo "photo: $p" > "$p"; done'

# Sets $there to the names in the outbox: "a.jpg, b.jpg".
look_in_outbox() {
  local photo
  there=
  for photo in "$sandbox"/outbox/*; do
    [ ! -e "$photo" ] || there+=${there:+, }${photo##*/}
  done
}

prepare=$fresh run_script send.sh kettle.jpg "blue mug.jpg" tray.jpg
look_in_outbox
tried='./send.sh kettle.jpg "blue mug.jpg" tray.jpg'
[ "$there" = "kettle.jpg" ] && fail "$tried copied only the first photo."
[ "$there" = "kettle.jpg, tray.jpg" ] && fail "$tried copied kettle.jpg and tray.jpg, but not \"blue mug.jpg\". Is every name kept in one piece?"
[ "$there" = "blue mug.jpg, kettle.jpg, tray.jpg" ] ||
  fail "After $tried, ~/outbox should contain these three photos. It contains: ${there:-nothing}${err:+  Error: ${err%%$'\n'*}}"
last=${out##*$'\n'}
[ "$last" = "Photos sent: 3" ] || fail "With three photos, the last line should be: Photos sent: 3  It was: ${last:-empty}"
[ -f "$sandbox/kettle.jpg" ] || fail "The photos arrive, but the originals are gone. Copy them instead of moving them."

# The web designer hasn't picked up everything: there is a photo from yesterday.
prepare="$fresh; echo lamp > outbox/lamp.jpg" run_script send.sh pan.jpg cup.jpg "mug (2).jpg" blue.jpg kettle.jpg
look_in_outbox
[[ $there == *lamp.jpg* ]] || fail "~/outbox already contained a photo, lamp.jpg, and the script removed it. It should only add the photos it was given."
[ "$there" = "blue.jpg, cup.jpg, kettle.jpg, lamp.jpg, mug (2).jpg, pan.jpg" ] ||
  fail "It works for three photos. With five others, and lamp.jpg already there, ~/outbox contains: ${there:-nothing}"
last=${out##*$'\n'}
[ "$last" != "Photos sent: 6" ] || fail "With five photos, it says: Photos sent: 6  There was already one photo in ~/outbox. Count the photos that were given, not the ones in the folder."
[ "$last" = "Photos sent: 5" ] || fail "With five photos, the last line should be: Photos sent: 5  It was: ${last:-empty}"
pass "Any number of photos in one go, whatever their names look like."
