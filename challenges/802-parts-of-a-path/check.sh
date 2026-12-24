# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script preview.sh executable

# One run for three photos: every output ends with a line "@".
deep="stock/hall 2/old.photos"
prepare='mkdir -p "stock/hall 2/old.photos" shelf
  echo tray > "stock/hall 2/old.photos/tea tray.v3.final.jpg"; echo cup > shelf/cup.jpg; echo pot > shelf/pot.jpg
  ./preview.sh shelf/cup.jpg 2>&1; echo @
  ./preview.sh "stock/hall 2/old.photos/tea tray.v3.final.jpg" 2>&1; echo @' \
  seconds=20 run_script preview.sh /home/learner/shelf/pot.jpg
says=$out$'\n'${err:+$err$'\n'}
try() { # try FOLDER FILE CONTENTS
  local folder=$1 file=$2 said=${says%%@*} place=$1 call="./preview.sh $1/$2"
  said=${said%$'\n'} says=${says#*@$'\n'}
  [[ $1/$2 != *" "* ]] || call="./preview.sh \"$1/$2\""
  [ "$place" != /home/learner/shelf ] || place=shelf
  [ -f "$sandbox/$place/$file" ] || fail "After $call, the original photo is gone. Copy it, don't move it."
  [ -f "$sandbox/$place/small-$file" ] ||
    fail "$call should create the file $folder/small-$file. It isn't there. The script said: ${said:-nothing}"
  [ "$(cat "$sandbox/$place/small-$file")" = "$3" ] || fail "After $call, the file $folder/small-$file isn't a copy of the photo."
  [ "$said" != "Made small-$file in $folder" ] || return 0
  [ "${said%%$'\n'*}" != "Made small-$file in $folder" ] ||
    fail "The first line of $call is right, but it should be the only one. After it comes: ${said#*$'\n'}"
  fail "$call makes the right copy. It should print: Made small-$file in $folder  It printed: ${said:-nothing}"
}
try shelf cup.jpg cup
try "$deep" "tea tray.v3.final.jpg" tray
try /home/learner/shelf pot.jpg pot
pass "Every preview lies next to its photo, however deep the folder."
