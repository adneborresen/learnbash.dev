---
id: empty-folders
title: Empty folders
kind: drill
level: Medium
topics: [search, files]
check: state
---

## Task

After a big tidy-up, `~/projects` is full of folders with nothing in them. Remove every empty
folder. A folder that contains only empty folders is empty too, so it goes as well. Of these,

```
report/draft.txt
report/old/2019/
```

`2019` goes, then `old`, because nothing else was in it. `report` stays: it has a file.

- No file may disappear, not even an empty or a hidden one. A folder with such a file isn't empty.
- `~/projects` itself stays.

## Hint 1

When the innermost folder goes, the one around it may become empty. So the work has to be done from
the inside out. List what you would remove before you remove it.

## Hint 2

`find` has a test for "empty", but it is true for empty files as well, so combine it with the type.
Its action that deletes works through the contents of a folder before the folder itself.

## Explanation

```sh
find ~/projects -type d -empty -delete
```

`-type d` takes only folders, `-empty` only those with nothing in them, not even a hidden file, and
`-delete` removes them. `-delete` also makes `find` look at the contents of a folder before the
folder itself (that is the option `-depth`). When it comes to `products`, it has already removed
`2024` and `2025`, so now `products` is empty as well, and after it `images`.

For a first look, use `-print` instead of `-delete`. It shows only the innermost folders: the ones
around them aren't empty yet.

The usual mistakes:

- `find ~/projects -empty -delete` also deletes the empty files. An empty file can have a meaning,
  like the `.keep` here or a file `done` that a program looks for.
- `find ~/projects -type d -empty -exec rmdir {} +` works from the outside in and collects all names
  before it runs `rmdir`. The innermost folders go, and you would have to repeat it until nothing is
  found.
- `-delete` in front of the tests: `find ~/projects -delete -type d -empty` deletes everything,
  because `find` works through its expression from left to right.

`rmdir` refuses to remove a folder that has something in it. That makes it a safe tool for this job:

```sh
find ~/projects -mindepth 1 -depth -type d -exec rmdir {} \; 2> /dev/null
```
