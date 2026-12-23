# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p downloads/website pictures
pictures=(kettle.jpg mug-blue.jpg mug-blue.JPG IMG_0412.JPG IMG_0413.JPG IMG_0419.JPG "window display.JPG"
  "tea tray.jpg" logo.png "floor plan.png" banner-2026.png "team photo (final).png")
for name in "${pictures[@]}"; do printf 'picture: %s\n' "$name" > "downloads/$name"; done
others=(kettle.jpg.txt jpg-export.log invoice-1040.pdf "price list.ods" photos.zip png2pdf logo.svg
  newsletter.html IMG_0420.JPG.part jpg "how to resize a png")
for name in "${others[@]}"; do printf 'not a picture: %s\n' "$name" > "downloads/$name"; done
printf 'picture: small logo\n' > downloads/website/logo.png
printf 'picture: header\n' > downloads/website/header.jpg
printf '<img src="logo.png">\n' > downloads/website/index.html

# How both folders should look at the end.
mkdir -p "$EXPECTED/pictures"
cp -a downloads "$EXPECTED/downloads"
(cd "$EXPECTED/downloads" && mv "${pictures[@]}" ../pictures/)
fix_owner
