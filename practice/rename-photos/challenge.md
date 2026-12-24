---
id: rename-photos
title: Photos by date
kind: script
level: Hard
topics: [files, loops, robust scripts]
check: state
edit: [rename-photos.sh]
---

## Task

`IMG_2041.JPG`, `mug (2).jpg`, `new.jpg`: nobody can find anything in the photo folder. Write
`~/rename-photos.sh`, so that `./rename-photos.sh FOLDER` names every photo after the day it was
last changed, with a number that starts at 001 every day:

```
IMG_2041.JPG -> 2026-07-14_001.jpg
mug (2).jpg -> 2026-07-14_002.jpg
new.jpg -> 2026-07-15_001.jpg
```

- The photos are the files directly in FOLDER whose name ends in `.jpg`, in capital or small
  letters. Everything else stays as it is.
- Within a day, the photos are numbered in the order of their time, the oldest first.
- The script prints a line `OLD -> NEW` for each photo, as above, without the folder.
- With **`-n`** in front of the folder, it prints exactly the same lines but renames nothing.
- **No photo may be lost.** One that already has a name of this form keeps it and isn't mentioned.
  The others get the lowest numbers of their day that are still free. So it is safe to run the
  script again.
- If FOLDER isn't a folder, there is a message on the error output, exit status 1, and nothing else.

`~/photos` is there for trying it out. Begin with `-n`.

## Hint 1

Make a list first: date, time and name of each photo, sorted by time. Then go through it line by
line. To find a number, ask the folder whether a name is taken. But with `-n`, nothing you have
planned is in the folder yet, so the script has to remember the last number of each day itself.

## Hint 2

`find . -maxdepth 1 -type f -iname '*.jpg' -printf '%T@ %TY-%Tm-%Td %f\n' | sort -n` gives the
seconds since 1970, the day and the name. `while read -r _ day old` takes a line apart. An
associative array, `number[$day]`, remembers the last number.
`printf -v new '%s_%03d.jpg' "$day" "$n"` puts the name together, and a small loop counts on while
`[ -e "$new" ]`.

## Explanation

```sh
cd "$folder" || exit 1
declare -A number
while read -r _ day old; do
  [[ $old =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{3}\.jpg$ ]] && continue
  n=$((${number[$day]:-0} + 1))
  printf -v new '%s_%03d.jpg' "$day" "$n"
  while [ -e "$new" ]; do
    n=$((n + 1))
    printf -v new '%s_%03d.jpg' "$day" "$n"
  done
  number[$day]=$n
  echo "$old -> $new"
  [ -n "$dry_run" ] || mv -- "$old" "$new"
done < <(find . -maxdepth 1 -type f -iname '*.jpg' -printf '%T@ %TY-%Tm-%Td %f\n' | sort -n)
```

There are three separate steps: list, plan, act. `find` lists the photos with everything you need to
know about them, and `sort -n` puts the oldest first. `read` splits each line into three parts. The
last variable gets the whole rest, so spaces inside a name are safe.

Every photo gets its number in the same way, with or without `-n`. The only difference is the last
line. That is how a dry run should be built. If it has code of its own, sooner or later it promises
something else than what happens.

`mv` overwrites without asking, so the loop asks `[ -e "$new" ]` before it settles on a name. This
is what makes the second run safe: the photos of yesterday have their names, and one that arrives
later gets the next free number. A script that simply starts at 001 again would replace the first
photo of the day with another one.

The array is there for the dry run. With `-n`, no file is renamed, so the folder alone would say
that `_001` is still free for every photo of the day.

The date is the time of the last change, which a camera sets when it writes the file. Copying with
`cp` sets it to now, unless you use `cp -p`. If photos went through many hands, the date inside the
photo (EXIF) is more reliable, but reading that takes a program like `exiftool`.

Instead of `find`, a loop can ask for the time of each file with `date -r "$file" '+%s %F'` or
`stat -c '%Y %n' -- *`. If names could contain line breaks, end the records with `\0` instead of
`\n` and use `sort -z` and `read -d ''`.
