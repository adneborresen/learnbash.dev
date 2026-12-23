---
id: deploy-and-roll-back
title: Deploy and roll back
module: projects
concept: "Project: change something live, with a way back"
introduces: []
reuses: ["ln -s", readlink, cp, "mkdir -p", "sort -nr", tail, "awk -v", "$( )", "$(( ))", if, functions, "||", "[ ]", "usage message", ">&2", exit, rm]
check: state
edit: [deploy.sh]
other_ways:
  a-loop-for-the-numbers: "Loops instead of `sort` to find the numbers. The new link is made under another name and moved over the old one."
---

## Story

Friday, ten to five. Luca has copied the new website over the old one, and now it has no shopping basket. The
old one? There is no old one any more. Wanjiru spent the evening putting it together again from three backups.
"Next time," she said, "we want to be back in one second."

## Goal

Write `~/deploy.sh`. It keeps every version of the website as a **release** with a number, and a link says which one is
live:

```
site/current -> releases/9
site/releases/8/
site/releases/9/
```

Visitors only ever get what is behind `~/site/current`.

**`./deploy.sh FOLDER`** makes a new release from a folder:

1. The whole folder is copied to `~/site/releases/N`. N is one more than the highest number there, or 1 for the
   very first release.
2. `~/check-site.sh` looks through the copy. It takes a folder and ends with status 0 if the site is good.
3. Only then does `~/site/current` lead to the new release. The script prints `Live: release 10`, with the real
   number, and ends with status 0.

**If a file can't be copied, or the check says no,** nothing changes for the visitors. The new release is
deleted again, there is a message on the error output, and the exit status is 1.

**`./deploy.sh --back`** goes back to the release before the one that is live: the one with the next lower number
that exists. It prints `Live: release 9` like above. Only the link changes, and no release is deleted. If there is no
lower number, there is a message on the error output, the exit status is 1, and nothing changes.

**For any other call,** without a folder or with one that doesn't exist, the line
`Usage: ./deploy.sh FOLDER | --back` appears on the error output, and the exit status is 2.

`~/site/current` must be a symbolic link, not a copy. If `~/site` doesn't exist yet, the script creates it. To try it,
there are two new versions: `winter-site` is good, and in `spring site` a price is missing.

## Hint 1

Three small tasks are in it, and each can be a function or a line of its own: Which numbers are there, in the right
order? Which one is live? And make the link lead to number N. If these three work, both jobs are put together from
them.

## Hint 2

- `ls` puts 10 before 9. `sort -n` doesn't.
- `readlink` tells you where a link leads, and the number is the part behind the last `/`.
- `cp -r` copies a folder with everything in it, and it fails if one file couldn't be copied. If the second folder
  doesn't exist yet, it becomes a copy of the first one.
- `ln -sf` replaces a link to a file. But if the link leads to a **folder**, `ln` goes into that folder and makes the
  new link there. With `-n` as well, it treats the link as what it is.

## Hint 3

```sh
numbers() { ls ~/site/releases | sort -n; }
go_live() {
  ln -sfn "releases/$1" ~/site/current
  echo "Live: release $1"
}
```

The highest number is the last line of `numbers`. For `--back`, you need the last of those that are lower than the
live one:

```sh
previous=$(numbers | awk -v live="$live" '$1 < live' | tail -n 1)
```

And for a new release, copying and checking belong into one condition:

```sh
if ! cp -r -- "$1" "$new" || ! ~/check-site.sh "$new"; then
  …
fi
```

Then try it: `winter-site`, `spring site`, `--back` until it says no, and `winter-site` once more. Look at
`ls -l ~/site ~/site/releases` in between.

## Explanation

The trick is to separate two things that Luca did in one: **bringing the files** and **switching over**. Bringing
the files takes a while and can fail in many ways, but nobody sees it. Switching over is one small link. That's also
why the way back is so short: the old version is still there, complete, and nothing has to be copied or repaired.

| Something goes wrong while | The visitors see |
|---|---|
| copying | the old site |
| checking | the old site |
| the new site is live | the new site, until somebody types `--back` |

**A link to a folder** is a trap for `ln`:

```sh
ln -sf  releases/10 ~/site/current     # makes ~/site/releases/9/10
ln -sfn releases/10 ~/site/current     # changes ~/site/current
```

The first one doesn't complain. The old site just stays live, with a strange link in it.

The path in the link, `releases/10`, is followed from the folder that the link is in. So it's right no matter where
you are when you run the script.

**"The one before" isn't "one less".** Release 8 may have been deleted last year. And the next number is one more than
the **highest**, not one more than the live one. After going back from 10 to 9, a new release 10 would be copied into
the old one.

**Without a gap.** With `rm` first and `ln -s` after it, there is no site for a moment, and with enough visitors
somebody will notice. GNU `ln -sfn` avoids that: it makes the new link under another name and renames it to
`current`, and renaming replaces the old link in a single step. The `ln` of a Mac deletes the old one first.
<!-- TODO-REVIEW: macOS ln -sfn unlinks first (FreeBSD ln.c does unlink, then symlink); GNU ln renames in coreutils 9.7 (tried); since which version? -->
Where that matters, people write the two steps out:

```sh
ln -s releases/10 ~/site/next
mv -T ~/site/next ~/site/current
```

(`-T` tells GNU `mv` not to go into the folder, as `-n` does for `ln`.)

What this script doesn't do yet: if somebody stops it with <kbd>Ctrl</kbd>+<kbd>C</kbd> while it copies, half a
release is left behind, and one day `--back` could lead there. A `trap` could clean that up. And two people who
deploy at the same moment could get the same number. For that, there is `flock`.

Programs such as Capistrano put websites online in the same way, with a folder `releases` and a link `current`. If you
meet one of these on a server some day, you know how to get back.
