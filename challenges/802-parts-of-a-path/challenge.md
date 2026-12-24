---
id: parts-of-a-path
title: Parts of a path
module: data-in-bash
concept: "Cutting a path into folder and file name"
introduces: ["${ ##}"]
reuses: ["${ %}", "$1", "*", cp, relative path, quoted variables]
check: state
edit: [preview.sh]
other_ways:
  basename-and-dirname: "`basename` and `dirname` are made for this. They also get it right for a photo without a folder in front."
---

## Story

The website shows a small preview of every photo. The picture program makes it from a copy that lies
next to the original and has `small-` in front of its name. Tariq's script `~/preview.sh` makes that
copy. It works for photos in the home folder. But the shop sorts its photos into folders, and for
`photos/kitchen/mug.jpg` it tries to create `small-photos/kitchen/mug.jpg`. There is no folder
`small-photos`.

## Goal

Change `~/preview.sh` so that it works for a photo in any folder:

```sh
./preview.sh photos/kitchen/mug.jpg
```

must create the copy `photos/kitchen/small-mug.jpg` and print exactly

```
Made small-mug.jpg in photos/kitchen
```

- Some photos lie two folders deep, others four or more. There is always at least one folder in front
  of the name.
- Folders and names can contain spaces, and more than one dot: `watering can.v2.jpg`.
- The originals stay where they are.

There are three photos in `~/photos` to try it on.

## Hint 1

The script receives one long text, and you need two parts of it: the name after the last `/`, and
everything before that `/`. Then you can put them together again with `small-` in between.

## Hint 2

You know `${file%.txt}`, which cuts something off the end. `#` does the same at the beginning. What to
cut off may contain a `*`, as in file names: `*/` is "anything, and then a slash". A single `#` or `%`
cuts off as little as possible. A double one, `##` or `%%`, cuts off as much as possible.

## Hint 3

These are the two parts:

```sh
file=${1##*/}
folder=${1%/*}
```

Now change the `cp` and the `echo`, so that the copy becomes `"$folder/small-$file"`.

## Explanation

`#` cuts from the beginning of a value, `%` from the end. What follows is a pattern, like the ones for
file names. If the pattern fits in several ways, the single sign takes the shortest piece and the
double sign the longest.

With `path="photos/garden/2027/can.v2.jpg"`:

| You write | It cuts off | It leaves |
|---|---|---|
| `${path##*/}` | everything up to the **last** `/` | `can.v2.jpg` |
| `${path#*/}` | everything up to the **first** `/` | `garden/2027/can.v2.jpg` |
| `${path%/*}` | everything from the **last** `/` | `photos/garden/2027` |
| `${path%%/*}` | everything from the **first** `/` | `photos` |

The variable itself stays as it is. On a US keyboard, `#` is to the left of `%`. That's a way to
remember which one works on the left side.

`${path##*/}` and `${path%/*}` are the pair you'll use all the time: the file name and its folder. For
file name endings it is the same idea with a dot. With `file=can.v2.jpg`, `${file##*.}` is `jpg` and
`${file%.*}` is `can.v2`.

The usual mistake is one sign too few. `${1#*/}` looks right as long as you test it with
`kitchen/mug.jpg`. One folder deeper, there is still a folder in front of the name.

If the pattern isn't found, nothing is cut off. For a plain `mug.jpg` without a folder, `${1%/*}` is
`mug.jpg`, and the script would look for a folder of that name. Two older commands take care of such
cases: `basename "$1"` prints the file name, and `dirname "$1"` the folder, or `.` if there is none.
You can use them with `$(…)`. They are separate programs, so in a loop over thousands of files they
are noticeably slower.
