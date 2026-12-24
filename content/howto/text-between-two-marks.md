---
title: How do I get the text between two marks?
description: Take out what stands between brackets, quotes or two words in Bash, and the lines between two marked lines of a file.
category: Text and variables
keywords: [text between two strings, extract between brackets, between quotes, between two patterns, substring between characters, lines between two lines, extract substring]
related: [syntax/string-operations, syntax/regex-match, commands/sed, commands/grep, howto/numbers-out-of-a-text]
exercises: [between-two-marks, just-the-match, only-some-lines]
setup: |
  cat > app.log <<'XSETUPX'
  08:14 [payment] card refused
  08:20 shop restarted
  09:02 [search] timeout [try 2]
  XSETUPX
  cat > shop.conf <<'XSETUPX'
  name=Lamps and more
  # begin prices
  lamp=25
  desk=140
  # end prices
  city=Oslo
  XSETUPX
---

```run
line="08:14 [payment] card refused"
rest=${line#*"["}
part=${rest%%"]"*}
echo "$part"
```

```output
payment
```

The first step removes everything up to and including the first `[`. The second removes the next `]` and everything after
it. The marks are in quotes, because `[` and `*` have a meaning in such patterns.

A mark can be longer than one character. Here the first is `alt="`, and the second the next quote:

```run
tag='<img src="lamp.png" alt="Desk lamp">'
rest=${tag#*'alt="'}
echo "${rest%%'"'*}"
```

```output
Desk lamp
```

## The marks may be missing

Then nothing is cut off, and you get the whole text. Ask first:

```run
line="08:20 shop restarted"
if [[ $line == *"["*"]"* ]]; then echo "has a part"; else echo "no part"; fi
```

```output
no part
```

## In every line of a file

`grep -o` prints only what matches, here a bracket, anything but a closing one, and the closing one. `tr` removes the
brackets:

```run
grep -o '\[[^]]*\]' app.log | tr -d '[]'
```

```output
payment
search
try 2
```

To get only the first one in each line, use `sed` with a group. `-n` and `p` leave out the lines without a match:

```run
sed -nE 's/^[^[]*\[([^]]*)\].*/\1/p' app.log
```

```output
payment
search
```

## The lines between two lines

```run
sed -n '/^# begin/,/^# end/{//!p;}' shop.conf
```

```output
lamp=25
desk=140
```

`/…/,/…/` chooses the lines from the first mark to the second. `//` is the pattern that was used last, and `!p`
prints only what doesn't match it, so the marks themselves are left out. To keep them, write
`/^# begin/,/^# end/p`. If the marks occur several times, you get the lines of every pair.

## Usual mistakes

- **`%` instead of `%%`.** `${rest%"]"*}` cuts at the *last* `]`, so with two pairs of brackets you get too much.
- **`.*` in `sed` or `grep`** takes as much as it can: `\[.*\]` goes from the first `[` to the last `]`. Write
  `[^]]*`, anything but the closing one.
- **HTML and JSON.** The same page or data may come with other quotes or line breaks tomorrow, and the marks no longer
  fit. For JSON, use [`jq`](/commands/jq/).
