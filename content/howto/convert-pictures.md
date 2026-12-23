---
title: How do I resize or convert many pictures at once?
description: "Make a whole folder of photos smaller, turn PNG or HEIC into JPEG or WebP, and remove the place where a photo was taken, without touching the originals."
category: Files and folders
keywords: [imagemagick, resize images, batch resize, convert png to jpg, heic to jpg, jpg to webp, mogrify, remove exif, remove gps from photo, compress images, "magick command not found", image too large]
related: [guides/safe-loops-over-files, syntax/for-loop, howto/rename-many-files, howto/work-with-pdfs, howto/convert-audio-and-video, guides/parallel, howto/name-without-extension]
exercises: [only-the-pictures, photo-archive]
---

With ImageMagick (`sudo apt install imagemagick`) and a loop. The small copies go into a folder of their own, so the originals stay as
they are:

```sh
mkdir -p small
for file in *.jpg; do
  convert "$file" -auto-orient -resize '1600x1600>' -strip -quality 82 "small/$file"
done
```

| Part | What it does |
|---|---|
| `-auto-orient` | Turns the picture upright, as the camera was held, see [below](#pictures-on-their-side) |
| `-resize '1600x1600>'` | Makes the longer side 1600 pixels. The `>` leaves smaller pictures as they are |
| `-strip` | Removes what the camera wrote into the file: place, time, model. If the colours get paler, see [below](#before-you-publish-a-photo) |
| `-quality 82` | How much detail JPEG keeps, from 1 to 100. For websites, 75 to 85 is usual |

The result for three photos:

```
$ identify small/*.jpg
small/desk lamp.jpg JPEG 1200x1600 1200x1600+0+0 8-bit sRGB 352394B 0.000u 0:00.000
small/lamp.jpg JPEG 1600x1200 1600x1200+0+0 8-bit sRGB 358316B 0.000u 0:00.000
small/mug.jpg JPEG 800x600 800x600+0+0 8-bit sRGB 102593B 0.000u 0:00.000
$ du -sh --exclude small .
7.6M	.
$ du -sh small
808K	small
```

`identify` shows the format and the size of a picture. The mug had only 800 pixels, and kept them. (ImageMagick isn't on this site's
practice machine. We ran the examples on Ubuntu 24.04 and 26.04, with test pictures.)

## `convert` or `magick`?

Version 7 has renamed the program. `convert -version` or `magick -version` tells you which one you have:

| System | Version | Write |
|---|---|---|
| Ubuntu 24.04 | 6 | `convert`. There's no `magick` yet |
| Ubuntu 26.04 | 7 | `magick`. `convert` still works |

The rest of the line is the same. A script that should run on both can choose at the top:

```sh
im=$(command -v magick || command -v convert) || { echo "please install imagemagick" >&2; exit 1; }
"$im" lamp.jpg -resize '1600x1600>' lamp-small.jpg
```

## Change the format

The ending of the new name decides: `convert logo.png logo.webp`. All PNG files in a folder, as JPEG:

```sh
mkdir -p jpg
for file in *.png; do
  convert "$file" -background white -flatten -quality 85 "jpg/${file%.png}.jpg"
done
```

`${file%.png}` is [the name without its ending](/howto/name-without-extension/). JPEG has no transparency: without
`-background white -flatten`, transparent parts become black. JPEG and WebP suit photos. Drawings and screenshots with text stay sharper
as PNG. A JPEG that you save as PNG only gets larger, not better.

**HEIC, the photos of an iPhone.** On Ubuntu, one more package is needed, or `convert` says `Unsupported codec`, and `magick`
`No decoding plugin installed for this compression format`:

```sh
sudo apt install libheif-plugin-libde265
mkdir -p jpg
for file in *.heic *.HEIC; do
  [[ -e $file ]] || continue
  convert "$file" -auto-orient -quality 88 "jpg/${file%.*}.jpg"
done
```

The new file may still contain the place where the photo was taken. Add `-strip` if others will see it. (We tried this with HEIC files
that we made ourselves, not with an iPhone.)

## Before you publish a photo

A photo from a phone often contains the place where it was taken, to a few metres. Look at it with `exiftool` (package
`libimage-exiftool-perl`):

```
$ exiftool -GPSLatitude -GPSLongitude -Model lamp.jpg
GPS Latitude                    : 59 deg 54' 50.04" N
GPS Longitude                   : 10 deg 45' 7.92" E
Camera Model Name               : EOS R10
```

Many social networks remove this, but your own website, a mail or a shared folder doesn't. `-strip` in the loop above takes everything out.

It also takes out the note which range of colours the picture uses. iPhones and other newer phones use a wide one, and without the note
such photos look paler. For these, write `+profile '!icc,*'` instead of `-strip`. It keeps this note and removes the place and the rest.

To remove only the place from a file, for good, and keep the picture itself and its date unchanged:

```sh
exiftool '-gps*=' -overwrite_original lamp.jpg
```

Without `-overwrite_original`, a file `lamp.jpg_original` stays beside it, with the place still in it. Many instructions show
`-gps:all=`. Some programs write the place twice, and that removes only one of them.

## Pictures on their side

A camera that is held upright often saves the picture on its side, with a note "please turn". `-strip` deletes the note, and then the
picture stays on its side for good. So always use `-auto-orient` with it: that really turns the picture. To turn one yourself:
`convert mug.jpg -rotate 90 mug-turned.jpg`.

## `mogrify` overwrites your originals

Many instructions use `mogrify`, because it needs no loop. **`mogrify -resize 50% *.jpg` replaces every picture by the smaller one, without
asking.** Give it another folder with `-path`. It has to exist:

```sh
mkdir -p small
mogrify -path small -auto-orient -resize '1600x1600>' -strip -quality 82 *.jpg
```

## Usual mistakes

- **The `>` without quotes.** For the shell, it's a [redirection](/syntax/redirect-output/) into the next word. The loop above then works
  without a message, but makes small pictures larger and **leaves the place in them**, and an empty file called `-strip` appears. Always
  write `'1600x1600>'`. If the name of a picture comes next, `convert` fails and that picture is empty afterwards.
- **`convert *.jpg small.jpg`** makes `small-0.jpg`, `small-1.jpg` and so on, and doesn't resize them. For many files, use the loop.
- **`magick: command not found`.** You have version 6: write `convert`.
- **`unable to open image 'small/lamp.jpg': No such file or directory`.** The folder for the results doesn't exist.
- **`unable to open image '*.jpg': No such file or directory`.** No file here has this ending. Many cameras write `.JPG`, and for Linux
  that's another ending: `for file in *.JPG`.
- **Saved several times.** JPEG loses a little each time. Always start from the originals.
