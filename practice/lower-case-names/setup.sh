# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir photos
n=0
for name in IMG_0412.JPG IMG_0413.JPG "Blue Mug.JPG" "blue mug 2.jpg" Kettle.jpg kettle.jpg tray.png \
  "Tea-Pot (Side View).Jpeg" Cup.jpg CUP.JPG teaCup.jpg BOWL; do
  n=$((n + 1))
  printf 'photo %02d\n' "$n" > "photos/$name"
done
fix_owner
