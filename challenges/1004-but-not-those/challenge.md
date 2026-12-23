---
id: but-not-those
title: But not those
module: many-files
concept: "Leaving things out of a search"
introduces: ["find !"]
reuses: [find, "find -type", "*", quoting, ">"]
check: state
---

## Story

The shop's website will soon be available in Portuguese. Yara is sending the texts to a translation
agency, which charges for every text it gets. Last year somebody sent the whole folder `~/texts`, and
the shop paid for the translation of nine old pages that no longer exist.

## Goal

Write the paths of the texts that should be translated into `~/to-translate.txt`, one per line and in
any order. That is every file in `~/texts` and all folders in it, **except**

- the files in any folder called `archive`. There are several of them, at different depths.
- the drafts. Their names end in `-draft.txt`.

Watch out for `about/our-photo-archive.txt`. It is an ordinary page and has to be translated.

## Hint 1

So far you have told `find` what you want. Here it is easier to say what you don't want. `find` can
turn any of its tests around.

## Hint 2

An `!` in front of a test means "not". `! -name '*.jpg'` lets everything through that doesn't end in
`.jpg`. Leave a space after the `!`.

For the archives, `-name` is no help. It only looks at a file's own name, and the files in there have
ordinary names. The test `-path` works in the same way, but compares the **whole path**.

## Hint 3

The files of an archive have `/archive/` somewhere in their path:

```sh
find ~/texts -type f ! -name '*-draft.txt' ! -path '*/archive/*'
```

You should see 12 paths. Then send them to `~/to-translate.txt`.

## Explanation

**`!`** turns the test after it around: what it would let through is held back, and the other way
round. It only applies to that one test, so each thing you want to leave out needs its own `!`.

| Test | Compares | Example |
|---|---|---|
| `-name` | the last part of the path | `returns-2022.txt` |
| `-path` | the whole path | `/home/learner/texts/help/archive/returns-2022.txt` |

The usual mistake is `! -name archive`. It does leave something out, namely the folder itself. The
files in it are looked at one by one, and none of them is called `archive`. Another one is
`! -path '*archive*'` without the slashes. That loses `our-photo-archive.txt` as well.

In the pattern of `-path`, `*` also matches slashes. So `'*/archive/*'` fits at any depth.

Two more ways to look at less:

- **`-maxdepth 1`** doesn't go into any folder. Only what lies directly in the starting folder is
  examined, `-maxdepth 2` goes one level further. It comes first, before the tests:
  `find ~/texts -maxdepth 1 -type d`.
- **`-prune`** stops `find` from entering a folder. With `! -path`, it still walks through every
  archive and throws the results away. That doesn't matter here, but it does with a million files:

```sh
find ~/texts -name archive -prune -o -type f ! -name '*-draft.txt' -print
```

Read `-o` as "or else": if it is called `archive`, don't go in, or else, if it is a file and not a
draft, print it. The `-print` at the end is needed in this form. Without it, the archive folders
themselves would be printed too.

If you leave out the space, as in `!-name`, Bash thinks you mean an old command from your history and
says `event not found`.
