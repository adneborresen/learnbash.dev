---
id: an-exact-copy
title: An exact copy
module: storage
concept: "Making one folder the same as another"
introduces: ["rsync"]
reuses: ["cp", "ls", "diff"]
check: state
---

## Story

The help pages of the shop are written in `~/help-pages` and then copied to the website, into
`~/website/help`. Until now, Yuki did that with `cp`. It adds what is new, but it never takes anything
away: customers still find the page about the Christmas sale of last year, and the one that says they
have 60 days to send things back. Both were deleted from `~/help-pages` long ago.

## Goal

Make `~/website/help` an exact copy of `~/help-pages`:

- the same files and folders, with the same contents and the same dates, also the hidden one
- directly in `~/website/help`, not one folder deeper
- nothing else: what isn't in `~/help-pages` any more is gone from the copy, too

`~/help-pages` and the other pages in `~/website` stay as they are.

You could delete the old copy and make a new one. But then the website would have no help pages for a
moment, and with thousands of pictures it would take ages, every time. There is a better way.

## Hint 1

You need a program that compares two folders first and then changes only what is different, in both
directions: adding and removing. As it can delete, it's good that it can also just show you what it would do.

## Hint 2

The program is `rsync`: `rsync OPTIONS FROM TO`.

- `-a` ("archive") takes everything below a folder and keeps the dates and permissions.
- `--delete` removes from the copy what the original doesn't have.
- `-n` makes it a dry run: nothing is changed. With `-v` you see the list.

A slash at the end of the first folder makes a difference: `help-pages/` means "what is in it",
`help-pages` means the folder itself.

## Hint 3

First the dry run:

```sh
rsync -avn --delete ~/help-pages/ ~/website/help/
```

Read the lines that begin with `deleting`. If they are right, run the same command without the `n`.

## Explanation

**`rsync`** compares two folders and transfers only the differences. It looks at the size and the date of
each file: if both are the same, the file is skipped. That's why the second run takes hardly any time, and
why it matters that `-a` keeps the dates.

| Option | Effect |
|---|---|
| `-a` | folders with everything in them, dates, permissions and links are kept |
| `-v` | names every file it copies or deletes |
| `-n` | only shows what would happen |
| `--delete` | deletes from the copy what isn't in the original |

The **slash after the first folder** is what most people get wrong:

| Command | Result |
|---|---|
| `rsync -a help-pages/ website/help/` | `website/help/index.html` |
| `rsync -a help-pages website/help/` | `website/help/help-pages/index.html` |

The slash after the second folder makes no difference here. `help-pages/*` is no replacement for
`help-pages/`: the `*` leaves out hidden files, and `--delete` doesn't clear the top folder then.

`--delete` does what it says, in the folder you name. With `~/website/` as the second one, it would delete the
whole website except the help pages. With the two folders swapped, it would make your original the same as
the old copy. In both cases, a dry run shows a long list of `deleting …`. So use `-n` first, every time you
write such a command anew.

`cp -a` keeps dates and hidden files as well, but it always copies everything and never deletes.

One more thing: an exact copy is not a backup. If you delete a page by mistake and run `rsync`, it's
gone from both places. A backup keeps older versions.

`rsync` can copy to another computer in the same way. Part 16 does that.
