---
id: count-by-extension
title: What kind of files?
kind: script
level: Medium
topics: [files, loops, arrays]
check: state
edit: [kinds.sh]
---

## Task

What is in this folder: mostly pictures, or mostly invoices? Write `~/kinds.sh`, so that
`./kinds.sh FOLDER` counts the files of each kind. Each line has a number and an ending, the most
frequent first:

```
12 jpg
4 pdf
4 txt
1 none
```

- The kind is what comes after the **last** dot of the name, in small letters: `IMG_2041.JPG` and
  `mug.jpg` are both `jpg`, and `site.tar.gz` is `gz`.
- Files without a dot in their name count as `none`.
- Endings with the same number are in alphabetical order.
- Only files count, and only those directly in the folder. Subfolders and hidden files (`.gitignore`)
  don't.
- For an empty folder the script prints nothing.
- If FOLDER isn't a folder, or is missing, there is a message on the error output and exit status 1.

There are two folders to try it on: `~/downloads` and `~/shop.new`. How much space there is between the
number and the ending doesn't matter.

## Hint 1

Separate the two halves of the job. A loop over the files finds out the ending of each. Counting
equal things and sorting them by number is a job you have done before with lines of text, and an
associative array can do it too.

## Hint 2

In a loop `for path in "$1"/*`, skip whatever isn't a file with `[ -f "$path" ] || continue`. Take
the folder off before you look for a dot: `name=${path##*/}`. Then `case $name in *.*)` tells you
whether there is one, and `${name##*.}` is what comes after the last. Print one ending per file, and
let `done | sort | uniq -c | sort -k 1,1nr -k 2,2` do the rest.

## Explanation

The loop only turns each file into its ending:

```sh
for path in "$1"/*; do
  [ -f "$path" ] || continue
  name=${path##*/}
  case $name in
    *.*) kind=${name##*.} ;;
    *) kind=none ;;
  esac
  echo "${kind,,}"
done | sort | uniq -c | sort -k 1,1nr -k 2,2
```

`${name##*.}` removes everything up to the last dot. If there is no dot, it removes nothing, so a
file `README` would become a kind of its own. That's what the `case` is for.

The folder has to go first. In `shop.new/README`, what follows the last dot is `new/README`.

`[ -f "$path" ]` does two jobs. It leaves out the subfolders, and it saves you in an empty folder:
there, `*` finds nothing and stays as it is, so the loop runs once with the name `downloads/*`.

At the end, `-k 1,1nr` sorts by the number, largest first, and `-k 2,2` decides between equal
numbers. With only `sort -nr`, the whole order is reversed, and equal numbers come out as `txt`
before `pdf`.

With an associative array, Bash counts by itself and only the sorting is left:

```sh
declare -A count
…
  count[$kind]=$((${count[$kind]:-0} + 1))
done
for kind in "${!count[@]}"; do echo "${count[$kind]} $kind"; done | sort -k 1,1nr -k 2,2
```

`"${!count[@]}"` is the list of keys. They come in no particular order, so this needs the `sort` as
well.
