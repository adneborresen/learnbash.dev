---
id: between-two-marks
title: Between two marks
kind: drill
level: Medium
topics: [sed, awk]
check: state
---

## Task

The newsletter program saves its drafts in `~/export.log`, mixed with its own messages. The text of a
draft stands between a line `BEGIN` and a line `END`. The file has more than one draft.

Save only the text of the drafts as `~/drafts.txt`: the lines between the marks, in the same order,
without the marks and without anything from outside them. An export such as

```
[08:00:01] draft 7
BEGIN
Dear customers,

  * new mugs
END
[08:00:02] saved
```

would give

```
Dear customers,

  * new mugs
```

- A mark is a line that consists of nothing but the word `BEGIN` or `END`. The words may also occur in
  the text.
- Blank lines and spaces in the text stay. Leave `~/export.log` unchanged.

## Hint 1

Whether a line belongs in the result depends on the last mark before it, not on the line itself. So
work with a range of lines, or remember whether you are between the marks. `^` and `$` make a pattern
fit whole lines.

## Hint 2

With `sed -n '/^BEGIN$/,/^END$/ { … }'` you handle only the lines from one mark to the next: print
those that aren't marks. With `awk`, a variable that you set at `BEGIN` and clear at `END` can
decide whether a line is printed.

## Explanation

```sh
awk '/^END$/ { inside = 0 } inside { print } /^BEGIN$/ { inside = 1 }' ~/export.log > ~/drafts.txt
```

`awk` tries the three rules on every line, in this order. The variable `inside` remembers which side
of the marks we are on. The order leaves out the marks by itself: at `END` it is switched off *before*
the line could be printed, at `BEGIN` it is switched on only *after* that. In the beginning
`inside` is empty, which counts as false.

The same with `sed`:

```sh
sed -n '/^BEGIN$/,/^END$/ { /^BEGIN$/d; /^END$/d; p }' ~/export.log
```

The two patterns with a comma are a range: from a line that fits the first to the next line that fits
the second, again and again until the file ends. Within the range, the marks are deleted and the rest is
printed. `-n` keeps `sed` from printing all the other lines.

The usual mistakes:

- Without `^` and `$`, the draft stops at `WEEKEND SALE` or `END OF SUMMER`, because `END` is in
  there too.
- `grep -v` for the marks and the messages works only as long as you know everything that can occur
  outside. The marks say where the text is, so use them.
- `sed '1,/^BEGIN$/d'` removes everything up to the first mark. That is handy for a file with one draft,
  but it leaves what is between the drafts.
