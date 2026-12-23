---
id: spaces-to-dashes
title: Spaces to dashes
kind: drill
level: Medium
topics: [files, loops]
check: state
---

## Task

The files in `~/manuals` go on the website, where spaces in a name turn into `%20` and links break.

Rename every file directly in `~/manuals` that has spaces in its name, so that each space becomes a
dash:

```
desk lamp.pdf          →  desk-lamp.pdf
desk  lamp v2.pdf      →  desk--lamp-v2.pdf
```

- Two spaces become two dashes. Everything else in the names stays.
- Files without a space keep their name.
- The folder `old versions` keeps its name, and so does everything in it.
- No file gets lost or overwritten. No two of the new names are the same.

## Hint 1

A pattern with a space in it picks only the names that need work. For each of them, work out the new
name and rename the file. Print the commands first to see what would happen.

## Hint 2

`*\ *` matches names with a space. `${f// /-}` is the value of `f` with every space replaced. Skip
what isn't a file with `[ -f "$f" ]`, and put quotes around both names. One of the names starts with
a dash, so tell `mv` with `--` that no options follow.

## Explanation

```sh
cd ~/manuals
for f in *\ *; do [ -f "$f" ] && mv -- "$f" "${f// /-}"; done
```

The shell replaces `*\ *` by the names that contain a space, each one kept in one piece.
`[ -f "$f" ]` is false for the folder `old versions`, so nothing happens to it.

`${f// /-}` has two slashes at the beginning: replace *all* spaces. With one slash, `${f/ /-}`, only
the first is replaced, and `coffee machine manual.pdf` becomes `coffee-machine manual.pdf`.

Then there is `- read me first.txt`. Somebody put a dash in front to have it at the top of the list.
`mv` takes a word that starts with a dash for an option and says `invalid option -- ' '`. After
`--`, everything is a name. `mv "./$f" "./${f// /-}"` helps as well, because the name then starts
with a dot.

Before you rename many files, put `echo` in front of `mv` and read what comes out. And use `mv -n`
when two files could end up with the same name: it never overwrites.

The same with `find`, which can select files only and doesn't go into folders with `-maxdepth 1`:

```sh
find . -maxdepth 1 -type f -name '* *' | while IFS= read -r f; do mv "$f" "${f// /-}"; done
```

There is also a command called `rename`, but two different programs have that name. With the one on
this machine it would be `find … -exec rename -a ' ' - {} +`; the one that Debian and Ubuntu offer
wants `'s/ /-/g'` instead. The loop works wherever there is Bash.
