---
id: only-the-pictures
title: Only the pictures
kind: drill
level: Easy
topics: [files, search]
check: state
---

## Task

`~/downloads` has become a mix of everything. Move the pictures from there to the folder
`~/pictures`, which already exists.

- A picture is a file whose name **ends** in `.jpg`, `.JPG` or `.png`.
- The names stay exactly as they are. Capital and small letters matter: `mug.jpg` and `mug.JPG`
  would be two different pictures.
- All other files stay in `~/downloads`.
- The folder `~/downloads/website` stays complete, with the pictures inside it.

## Hint 1

One pattern for each ending is enough, and one command can take several patterns. A `*` also matches
the spaces in a name.

## Hint 2

`*.jpg` stands for all names that end in `.jpg`, but not for those in `.JPG`. In `~/downloads`, give
`mv` the three patterns `*.jpg *.JPG *.png`, and the target folder last.

## Explanation

```sh
cd ~/downloads
mv *.jpg *.JPG *.png ~/pictures/
```

Bash replaces each pattern by the names that match it, and `mv` moves them all into the last thing on
the line, the folder. A name with spaces that comes from a pattern stays in one piece, so
`tea tray.jpg` needs no quotes here.

The dot and the place of the `*` matter:

| Pattern | Also matches |
|---|---|
| `*.jpg` | nothing else: the name must end there |
| `*.jpg*` | `kettle.jpg.txt`, a text about a picture |
| `*jpg*` | `jpg-export.log` as well |

Linux file names distinguish capital and small letters, so `*.jpg` misses everything that comes from
the camera. That is the usual mistake, and nothing warns you: `ls ~/downloads` afterwards shows what
is left.

A pattern without a folder in it looks only at the current folder, which is why `website` isn't
touched. `find` goes into every folder below, unless you limit it:

```sh
find ~/downloads -maxdepth 1 \( -iname '*.jpg' -o -name '*.png' \) -exec mv -t ~/pictures {} +
```

`-iname` ignores the difference between capital and small letters, and `-o` means "or".
