---
title: How do I add leading zeros to a number?
description: Pad numbers with zeros in Bash, so that 7 becomes 007 and files sort in the right order.
category: Text and variables
keywords: [leading zeros, zero padding, zero-padded number, pad number, fixed width number, "%03d", 001 002 003, number files, remove leading zeros]
related: [commands/printf, syntax/brace-expansion, commands/seq, errors/value-too-great-for-base, howto/rename-many-files]
exercises: [neat-columns, make-a-set, rename-photos]
setup: |
  mkdir photos
  touch photos/{1,2,10}.jpg
---

```run
number=7
printf -v padded '%03d' "$number"
echo "photo-$padded.jpg"
```

```output
photo-007.jpg
```

`%03d` means a whole number, at least 3 characters wide, filled up with zeros. A longer number stays complete.
`-v padded` puts the result into a variable instead of printing it.

If the width is in a variable too, write a star for it: `printf '%0*d' "$width" "$number"`.

## Count with zeros

```run
for number in {08..11}; do echo "backup-$number"; done
```

```output
backup-08
backup-09
backup-10
backup-11
```

This works when you can write both numbers down, and from Bash 4 on: the old one on a Mac leaves out the zeros. When
the end is in a variable, use [`(( ))`](/syntax/for-loop/) for the loop and `printf` as above.

## Number files so that they sort correctly

`10.jpg` comes before `2.jpg`, because names are compared character by character. This loop only prints the
commands. Remove `echo` when they look right:

```run
for file in photos/*.jpg; do
  number=${file##*/}
  number=${number%.jpg}
  printf -v new '%03d.jpg' "$(( 10#$number ))"
  echo mv -n "$file" "photos/$new"
done
```

```output
mv -n photos/1.jpg photos/001.jpg
mv -n photos/10.jpg photos/010.jpg
mv -n photos/2.jpg photos/002.jpg
```

The names have to be numbers only; with any other, the loop stops with an error. `10#` keeps it correct when some
files have their zeros already, as the next section explains. `mv -n` never overwrites a file.

## Remove the zeros, or calculate

For Bash, a zero at the beginning means an octal number, which counts in eights. So `08` is an
[error](/errors/value-too-great-for-base/), and `010` is 8. `10#` says that it's an ordinary decimal number:

```run
month=08
echo "$(( 10#$month ))"
printf '%02d\n' "$(( 10#$month + 1 ))"
```

```output
8
09
```

## Usual mistakes

- **`invalid octal number`** from `printf '%03d' 08`. The same reason: write `"$(( 10#$number ))"`.
- **`%3d`** without the zero fills up with spaces.
- **`%05.2f`** for decimals: the 5 is the whole width, with the point and the decimals. 7.5 becomes `07.50`.
- **Zeros in a file that a spreadsheet will open.** It usually removes them. Add them when you print or name something,
  not in the data.
