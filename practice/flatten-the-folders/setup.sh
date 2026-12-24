# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p album camera/harbour/evening "camera/summer fair/day 1" "camera/summer fair/day 2" camera/studio "$EXPECTED/album"
for path in IMG_0001.jpg harbour/IMG_0001.jpg harbour/IMG_0002.jpg harbour/evening/IMG_0001.jpg \
  "summer fair/IMG_0002.jpg" "summer fair/day 1/IMG_0001.jpg" "summer fair/day 1/IMG_0002.JPG" \
  "summer fair/day 2/IMG_0001.jpg" "summer fair/day 2/IMG_0003.jpg" studio/IMG_0001.jpg "studio/blue mug.jpg"; do
  for file in "camera/$path" "$EXPECTED/album/${path//\//-}"; do printf 'photo taken at: %s\n' "$path" > "$file"; done
done
printf 'Rain from three o'\''clock.\n' > "camera/summer fair/day 2/notes.txt"
printf 'thumbnails\n' > camera/studio/Thumbs.db
printf 'list of all .jpg files: later\n' > camera/studio/jpg.txt
keep camera
fix_owner
