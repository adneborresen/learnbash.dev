---
id: flatten-the-folders
title: Everything in one folder
kind: drill
level: Hard
topics: [files, search]
check: state
---

## Task

`~/camera` has the photos of a whole year, in folders and folders within folders. The camera starts
counting again in each of them, so the same file name occurs many times. The web designer wants all
photos in one folder.

Copy every photo into `~/album`, directly, without folders. The new name tells where the photo came
from: it is the path below `~/camera`, with a dash instead of every slash.

```
~/camera/IMG_0007.jpg                     →  ~/album/IMG_0007.jpg
~/camera/market/IMG_0007.jpg              →  ~/album/market-IMG_0007.jpg
~/camera/market/old hall/IMG_0007.jpg     →  ~/album/market-old hall-IMG_0007.jpg
```

- Photos are the files that end in `.jpg` or `.JPG`. Other files stay out of the album.
- All 11 photos have to arrive. `~/camera` stays as it is.

## Hint 1

First get a list of the paths *below* `~/camera`, so without the part in front. Then go through it line
by line: the new name can be made from the path itself.

## Hint 2

Go into `~/camera` first. `find . -type f -iname '*.jpg'` prints paths such as `./market/IMG_0007.jpg`.
Read them with `while IFS= read -r f`, cut off the `./` with `${f#./}` and replace every slash with
`${f//\//-}`. Quotes around every name.

## Explanation

```sh
cd ~/camera
find . -type f -iname '*.jpg' | while IFS= read -r f; do f=${f#./}; cp -- "$f" ~/album/"${f//\//-}"; done
```

`find` starts at `.`, so the paths it prints begin with `./`. `${f#./}` removes that. Otherwise the new names
would begin with a dot, and `ls` wouldn't even show them. In `${f//\//-}`,
the first two slashes say "replace all", `\/` is the slash to look for, and the last one separates it from
the dash that replaces it. `-iname` ignores case, so `.JPG` counts too.

The name is made before copying. That is the whole point: a plain

```sh
find ~/camera -iname '*.jpg' -exec cp -t ~/album {} +
```

copies all of them to a handful of names. `cp` notices when it would write the same name twice in one go
(`will not overwrite just-created`), but with `\;` instead of `+` it starts anew for each file and
overwrites without a word. Compare the numbers afterwards: as many files in the album as photos
in the folders.

Bash can also find the files itself. With `globstar`, `**` goes through all folders, and there is no `./`
to remove:

```sh
shopt -s globstar nocaseglob
for f in **/*.jpg; do cp -- "$f" ~/album/"${f//\//-}"; done
```

Can two photos still get the same name? Only if a folder name has a dash in the wrong place: `a/b-1.jpg`
and `a-b/1.jpg` both become `a-b-1.jpg`. `cp -n` wouldn't overwrite even then, and counting shows that one is
missing.
