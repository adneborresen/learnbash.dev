---
title: How do I count how often a text occurs?
description: Count a word in a file or in a whole folder with grep, or count every different value and put the most frequent first.
category: Files and folders
keywords: [count occurrences, count word in file, number of matches, word frequency, how many times, count duplicates, grep -c, most frequent]
related: [commands/grep, commands/uniq, commands/wc, howto/find-files-with-a-text, howto/remove-duplicate-lines]
exercises: [how-many-errors, just-the-match, count-repeat-visits, most-common-word]
setup: |
  cat > orders.csv <<'EOF'
  1001;lamp;red lamp, desk lamp
  1002;shelf;oak shelf
  1003;lamp;floor lamp
  1004;tray;pen tray
  1005;lamp;Lampshade, blue
  EOF
  mkdir -p logs
  printf 'timeout\nok\ntimeout\n' > 'logs/web 1.log'
  printf 'ok\ntimeout\n' > 'logs/web 2.log'
---

```run
grep -o 'lamp' orders.csv | wc -l
```

```output
6
```

`grep -o` prints each match on a line of its own, and `wc -l` counts the lines. To count the **lines** that contain the
text, however often, use `-c`:

```run
grep -c 'lamp' orders.csv
```

```output
3
```

`-i` counts `Lamp` as well. `-w` counts only whole words, so not the `lamp` in `lampshade`. `-F` takes a text with dots
or stars exactly as it is.

## In all files of a folder

`-r` searches the folder, and `-h` leaves out the file names. With `-c` you get a number for each file:

```run
grep -roh 'timeout' logs | wc -l
grep -rc 'timeout' logs | sort
```

```output
3
logs/web 1.log:2
logs/web 2.log:1
```

## Every different value

How many orders are there for each product? Take out the column, sort, count, and sort by the count:

```run
cut -d ';' -f 2 orders.csv | sort | uniq -c | sort -rn
```

```output
      3 lamp
      1 tray
      1 shelf
```

`uniq -c` counts equal lines that are next to each other, so the first `sort` has to be there. Instead of `cut`,
`grep -o` can take out what you want to count, such as all numbers: `grep -oE '[0-9]+' FILE`.

## Every word

`[[:alpha:]]+` stands for one or more letters, and `tr` turns capitals into small letters:

```run
grep -oE '[[:alpha:]]+' orders.csv | tr '[:upper:]' '[:lower:]' |
  sort | uniq -c | sort -rn | head -n 3
```

```output
      6 lamp
      2 tray
      2 shelf
```

## The number in a script

```run
count=$(grep -o 'lamp' orders.csv | wc -l)
if (( count > 5 )); then
  echo "The lamp is popular: $count times."
fi
```

```output
The lamp is popular: 6 times.
```

## Usual mistakes

- **`grep -c` for the number of matches.** It counts lines. Two matches in one line count once.
- **`uniq -c` without `sort`** lists the same value several times.
- **`grep -c` in a script with `set -e`**: when nothing matches, it prints 0, but the exit status is 1, and the script
  stops. Write `count=$(grep -c TEXT FILE) || true`.
