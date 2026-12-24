---
id: photo-archive
title: "Review: the photo archive"
module: many-files
concept: "Review: sorting many files safely"
introduces: []
reuses: ["find -type", "find !", "xargs -0", "read -d", for over files, shopt, "mkdir -p", "[ ]", "${ ##}", "${#}", "${ %}", quoted variables, mv]
check: state
edit: [sort-photos.sh]
---

## Story

The shop turns three, and Ngozi is making a wall of photos for the party. Everybody has handed in what
they had: two cameras, a phone, an old laptop. It is all in `~/cards` now, 27 photos in
folders inside folders. Before anybody can choose, they have to be in the archive, sorted by year.

## Goal

**Move** every photo from `~/cards` and the folders in it to `~/archive`, into the folder of the year it
was taken: `~/archive/2024`, `~/archive/2025` or `~/archive/2026`.

- A photo is a file whose name ends in `.jpg` or `.JPG`.
- The year is at the **beginning of its name**. Don't trust the folders: the one called `2024` on the old
  laptop has photos from 2025 in it.
- The cameras and the phone keep small copies in folders called `previews`, under the same names as the
  photos. These stay where they are, and so do all other files.
- Both cameras count from 1, so **different photos have the same name**, and some are already taken in
  the archive. No photo may be lost. Give the later one another name. It should still begin with the date
  and end in `.jpg` or `.JPG`; the rest is up to you.

You can write a script (`~/sort-photos.sh` is ready in the editor above the terminal) or type your
commands at the prompt. Only the result counts. If something goes wrong, **Reset** brings all photos back.

## Hint 1

Take it in steps, and only look at first. Which files are to be moved? You should get exactly 27, with no
preview and no text file among them. Then let your loop print where each of them would go, and check a few
of them, before anything moves.

## Hint 2

For each photo you need two things: its name without the folders in front, and the first four characters of
that name. The folder for 2026 doesn't exist yet. And before a photo moves, find out whether its new place
is already taken.

## Hint 3

One name occurs on three devices, so the second name you think of may be taken too. Go on
until you find a free one. At the end, the archive should have 31 photos, 27 new ones and the 4 that were
there before, and `~/cards` only previews and text files.

## Explanation

Every step of this task is one you know. What makes it a real one is that each step can go wrong in its
own way, and most of them without an error message:

| Step | What goes wrong easily |
|---|---|
| Choosing the files | previews in the archive; the photos ending in `.JPG` forgotten |
| Taking in the names | `Ngozi's phone` and `team dinner.JPG` fall apart |
| Finding the year | the folder's name used, which isn't the year of the photo |
| Making the folders | without a folder `2026`, `mv` calls the photo `2026`, and the next one replaces it |
| Moving | a photo replaced by another one with the same name |

The last one is the worst, because `mv` doesn't ask and doesn't tell. If you only count the photos in the
archive afterwards, you see that there are too few, but not which ones are missing.

The loop that looks for a free name is the one you wrote for the inbox in part 7. The ending needs a
little more care here, because it isn't always the same:

```sh
number=2
while [ -e "$target" ]; do
  target=~/archive/$year/${name%.*}-$number.${name##*.}
  number=$((number + 1))
done
mv "$photo" "$target"
```

`${name%.*}` is the name without its ending and `${name##*.}` the ending alone, so `.JPG` stays `.JPG`.
An `if` in place of the `while` would have been enough for two photos with the same name, and would have
lost the third.

For jobs like this, the way you work matters as much as the commands:

1. **Look.** Print the files you have chosen, and count them.
2. **Rehearse.** Put `echo` in front of `mv` and read what would happen. (That shows only the clashes with
   photos that are already in the archive, because none of the new ones arrives there yet.)
3. **Do it.**
4. **Count again.** 4 photos were in the archive and 27 came in, so there must be 31. If the numbers
   don't add up, you want to know now and not at the party.

With 27 photos, you could still check them one by one. With 27,000, these four steps are all you have.
