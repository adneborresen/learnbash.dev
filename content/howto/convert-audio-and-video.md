---
title: How do I convert audio and video files?
description: "With ffmpeg: take the sound out of a video, change MOV or MKV to MP4, make a video smaller, cut a piece, join files, make a GIF, and do it for a whole folder."
category: Files and folders
keywords: [ffmpeg, mp4 to mp3, mkv to mp4, mov to mp4, compress video, cut video, video to gif, wav to mp3, ffprobe, join videos, extract audio from video, "ffmpeg nostdin"]
related: [syntax/read-lines, guides/safe-loops-over-files, howto/convert-pictures, guides/parallel, howto/name-without-extension, howto/keep-running-after-logout]
exercises: []
---

`ffmpeg` does all of it (`sudo apt install ffmpeg`). The name after `-i` is the file to read, the last name is the new file, and its ending
decides the format:

```sh
ffmpeg -i holiday.mp4 sound.mp3                          # only the sound
ffmpeg -i holiday.mkv -c copy holiday.mp4                # MKV to MP4, the quality stays the same
ffmpeg -i holiday.mp4 -crf 28 smaller.mp4                # a smaller file
ffmpeg -ss 00:01:30 -i holiday.mp4 -t 20 piece.mp4       # 20 seconds, from 1:30 on
```

The original is only read. `ffmpeg` prints a lot: `-hide_banner` leaves out the beginning, and with `-loglevel error` you see only
errors. `q` stops it early. (It isn't on this site's practice machine. We ran the examples on Ubuntu 24.04 and 26.04, with test films
that `ffmpeg` makes itself.)

## Look first: what's in the file?

```
$ ffprobe -hide_banner holiday.mp4
…
  Duration: 00:00:10.00, start: 0.000000, bitrate: 37788 kb/s
  Stream #0:0[0x1](und): Video: h264 (High) (avc1 / 0x31637661), yuv420p(progressive), 1280x720 …
  Stream #0:1[0x2](und): Audio: aac (LC) (mp4a / 0x6134706D), 44100 Hz, mono, fltp, 69 kb/s (default)
```

A video file is a box, called a *container*: MP4, MKV, MOV, WebM. In it are *streams*, here a picture packed as H.264 and a sound packed
as AAC. Many tasks need only another box, and that takes a second. Packing the pictures anew takes minutes, and each time a little
quality is lost.

For a script, this prints only the length in seconds:

```
$ ffprobe -v error -show_entries format=duration -of csv=p=0 holiday.mp4
10.000000
```

## Another container: `-c copy`

`-c copy` moves the streams over as they are. It works from MKV or MOV to MP4 with the usual H.264 and AAC. If the new container can't
hold a stream, you get a message such as `Only VP8 or VP9 or AV1 video … are supported for WebM`. Leave `-c copy` out then, and `ffmpeg`
packs it anew.

**`ffmpeg` takes only one stream with pictures and one with sound, and doesn't mention the rest.** From a film with two languages and
subtitles, you get one language and no subtitles. This takes everything, and changes the subtitles into the kind that MP4 can hold.
Compare both files with `ffprobe` before you delete the old one:

```sh
ffmpeg -i film.mkv -map 0 -c copy -c:s mov_text film.mp4
```

For the sound alone, `ffmpeg -i holiday.mp4 -vn -c:a copy sound.m4a` is the best way: `-vn` means "no video", and the sound stays
exactly as it was. MP3 is only necessary for devices that can't play M4A. For music, `ffmpeg -i holiday.mp4 -b:a 192k sound.mp3` keeps
more than the standard, which is 128 kbit per second.

## Smaller

| Option | What it does |
|---|---|
| `-crf 28` | The quality for H.264. **Higher means smaller and worse**: 18 looks almost like the original, 23 is the standard, 28 is good enough for a chat |
| `-vf scale=-2:720` | Makes the picture 720 pixels high, the width follows. Fewer pixels need less space |
| `-an` | Leaves out the sound |

Try both on one minute first, with `-t 60`, and look at the result. The `-2` keeps the width an even number. With `-1`, `ffmpeg` may
stop with `width not divisible by 2`.

## Cut a piece

`-ss` before `-i` says where to begin, `-t` how long, as seconds or as `00:01:30`. With `-c copy` it's much faster, but not exact: a
copy can only begin at certain pictures, which are often several seconds apart. If the piece begins too early or with a still picture,
leave `-c copy` out.

## A whole folder

```sh
mkdir -p mp3
for file in *.wav; do
  ffmpeg -nostdin -loglevel error -n -i "$file" "mp3/${file%.wav}.mp3"
done
```

`${file%.wav}` is [the name without its ending](/howto/name-without-extension/). `-n` never overwrites, so you can start the loop again
after an interruption, and it goes on with the rest. Delete the file that was half finished first: `-n` keeps that one too.

**Always write `-nostdin` in a loop.** `ffmpeg` listens to the keyboard, because you can stop it with `q`. In a loop that gets its names
from `find` or a file, it reads those names instead:

```
$ find wav -name '*.wav' | while IFS= read -r f; do ffmpeg -loglevel error -i "$f" "${f%.wav}.mp3"; done
[in#0 @ 0x55b3a07e7d80] Error opening input: No such file or directory
Error opening input file ong 2.wav.
Error opening input files: No such file or directory
```

The file is called `wav/song 2.wav`. Its first letters are gone. Song 1 was left out altogether, without a message. The same happens
with `ssh`: [Read line by line](/syntax/read-lines/) explains it.

## Join files

Write the names into a list, one per line:

```
file 'part1.mp4'
file 'part2.mp4'
```

```sh
ffmpeg -f concat -safe 0 -i list.txt -c copy joined.mp4
```

This is right for pieces from the same camera or program. If they differ in size or format, there's often no error, but the result plays
wrongly. In our test, 5 and 5 seconds became 12. Convert all of them to the same size and format first.

## A GIF from a video

```sh
ffmpeg -ss 3 -t 2 -i holiday.mp4 -vf fps=10,scale=480:-1 clip.gif
```

Two seconds, ten pictures per second, 480 pixels wide. GIF files become large quickly. A website shows a short MP4 just as well.

## Usual mistakes

- **`File 'sound.mp3' already exists. Overwrite? [y/N]`** A script waits here for an answer. Decide beforehand: `-y` overwrites without
  asking, `-n` never overwrites.
- **`-n`, and the script believes that all went well.** `ffmpeg` says `already exists. Exiting.`, but its exit status is 0.
- **The new file plays on the computer, but not on a phone or in a browser.** Many newer phones record with 10 bits for each colour, and
  `ffmpeg` keeps that. Add `-pix_fmt yuv420p`.
- **`Output holiday.mp4 same as Input #0 - exiting`.** It can't change a file in place. Write a new one, look at it, then rename it.
- **`Unable to choose an output format for 'x.xyz'`.** The new name has no ending that `ffmpeg` knows.
- **`moov atom not found`.** The MP4 file isn't complete, often because the recording or the download broke off.
- **`Unsafe file name`** when joining: `-safe 0` is missing.
- **An option in the wrong place.** It belongs to the file name that comes after it: options for the new file stand between the two names.
