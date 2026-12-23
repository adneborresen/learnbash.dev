---
id: the-right-kind
title: The right kind
module: many-files
concept: "Finding only files, or only folders"
introduces: ["find -type"]
reuses: [find, "*", quoting, "|", wc]
check: answer
answer_label: "Number of files"
expected_answer: "16"
---

## Story

Ms Haddad, the shop's lawyer, wants to go through all its contracts, and she charges by the
document. How many are there? They are spread over the whole folder `~/office`, everybody has named
them in their own way, and the folders around them are called `contracts` as well.

## Goal

Count the **files** in `~/office`, in any folder at any depth, that have the word `contract` in their
name. Enter the number.

- Capital letters make no difference: `Contract-silva.pdf` counts too.
- Folders are not documents, so they don't count, whatever they are called.

You know a command that finds names, and one that counts lines. Start with
`find ~/office -name '*contract*'` and look closely at what it prints.

## Hint 1

There are two things wrong with that first list. Some lines in it are folders, and some files are
missing because their name has a capital `C`. `find` has a test for each of the two.

## Hint 2

`-iname` is `-name` without the difference between capitals and small letters. `-type f` only lets
files through (f for file, d for directory). You can write one test after the other; `find` then
prints only what passes both.

## Hint 3

Run `find ~/office -type f -iname '*contract*'` and see if the list looks right. Then count its lines
by adding `| wc -l`.

## Explanation

`find` looks at everything below the starting folder, one thing after the other, and puts each through
the **tests** you give. Only what passes all of them is printed.

| Test | Lets through |
|---|---|
| `-name '*contract*'` | this name, exactly as written |
| `-iname '*contract*'` | this name, in capitals or small letters or a mixture |
| `-type f` | ordinary files |
| `-type d` | folders (directories) |

Each test you add makes the list shorter, or leaves it as it is. Here is what the different searches
find in this office:

| Search | Lines |
|---|---|
| `-name '*contract*'` | 14: files and folders, but none with a capital |
| `-iname '*contract*'` | 22: all of them, with 6 folders |
| `-type f -iname '*contract*'` | 16: the documents |

To `find`, a folder is a thing with a name like any other. That's why it is a good habit to say
`-type f` whenever you mean files. It matters even more later in this part, when `find` doesn't only
print names but changes or deletes what it finds.

`-name` and `-iname` look at the last part of the path only. `contracts/2025/signatures.pdf` isn't in
the list, because the word is in the name of a folder around it and not in its own.

Don't forget the quotes around the pattern. Without them the shell may replace `*contract*` with names
from the current folder before `find` sees it.
