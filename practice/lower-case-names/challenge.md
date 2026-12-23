---
id: lower-case-names
title: Names in lower case
kind: drill
level: Medium
topics: [files, loops, variables]
check: state
---

## Task

Every camera and every colleague writes file names differently. Rename the files in `~/photos` so
that their names are in lower case, the ending included:

```
Desk Lamp.JPG   →   desk lamp.jpg
```

- If the lower-case name is already taken by another photo, the file keeps the name it has. No photo
  may be overwritten.
- Everything else about the names stays: spaces, digits, dashes.
- All 12 photos are still there at the end, with the same contents.

## Hint 1

Go through the files one by one and work out the lower-case name for each. Before renaming, ask
whether that name is free. Look at the list first: which files would collide?

## Hint 2

`${f,,}` is the value of `f` in lower case. `[ -e NAME ]` tells whether a name is taken, and it also
answers the question for names that are in lower case already.

## Explanation

```sh
cd ~/photos
for f in *; do [ -e "${f,,}" ] || mv -- "$f" "${f,,}"; done
```

`${f,,}` is the value in lower case; `${f^^}` would be upper case. `[ -e "${f,,}" ]` is true when
that name exists, and `||` runs `mv` only when it doesn't.

One test handles three cases:

- `IMG_0412.JPG`: there is no `img_0412.jpg`, so it is renamed.
- `tray.png` is in lower case already. The name exists, it is the file itself, and nothing happens.
- `Kettle.jpg`: `kettle.jpg` exists and is another photo. Both stay.

`Cup.jpg` and `CUP.JPG` are the subtle pair. At first `cup.jpg` is free, so the first one gets it.
When the loop comes to the second, the name is taken. That works because the test is made just
before each renaming, not once for all files in advance.

Without the test, `mv` replaces the photo that is there without a word. `mv -n` (no clobber) has the
same test built in:

```sh
for f in *; do mv -n -- "$f" "${f,,}"; done
```

Linux tells `Cup.jpg` and `cup.jpg` apart. macOS and Windows normally don't, which is how such pairs
cause trouble as soon as a folder is copied there: only one of the two arrives.
