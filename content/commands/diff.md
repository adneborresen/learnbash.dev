---
title: diff
description: Shows the differences between two files, or between two whole folders, line by line.
category: Working with text
keywords: [compare files, what changed, difference between two files, compare folders, compare directories, patch]
usage: diff [OPTION]... FILE1 FILE2
options:
  - flags: ["-u", "--unified"]
    text: Show the differences with - and + and a few unchanged lines around them, as git does.
  - flags: ["-U"]
    arg: NUM
    text: Like -u, with this many lines around each difference.
  - flags: ["-y", "--side-by-side"]
    text: Show both files next to each other.
  - flags: ["--suppress-common-lines"]
    text: With -y, leave out the lines that are the same.
  - flags: ["-W", "--width"]
    arg: NUM
    text: With -y, use at most this many columns of the screen.
  - flags: ["-r", "--recursive"]
    text: Compare folders with everything inside them.
  - flags: ["-q", "--brief"]
    text: Only say whether the files differ, not how.
  - flags: ["-s", "--report-identical-files"]
    text: Also say when two files are the same.
  - flags: ["-N", "--new-file"]
    text: Treat a missing file as an empty one, so its whole contents are shown.
  - flags: ["-x", "--exclude"]
    arg: PATTERN
    text: When comparing folders, skip files with names like this.
  - flags: ["-i", "--ignore-case"]
    text: Ignore the difference between upper and lower case.
  - flags: ["-w", "--ignore-all-space"]
    text: Ignore all spaces and tabs.
  - flags: ["-b", "--ignore-space-change"]
    text: Ignore how many spaces there are, but not whether there are any.
  - flags: ["-B", "--ignore-blank-lines"]
    text: Ignore added or removed empty lines.
  - flags: ["-Z", "--ignore-trailing-space"]
    text: Ignore spaces at the ends of lines.
  - flags: ["--strip-trailing-cr"]
    text: Ignore Windows line endings.
  - flags: ["--color"]
    text: Show removed lines in red and added lines in green.
related: [commands/patch, commands/cmp, commands/comm, syntax/process-substitution]
exercises: [spot-the-change, compare-without-files]
setup: |
  [ -e /dev/fd ] || ln -s /proc/self/fd /dev/fd
  cat > shop.conf.old <<'XSETUPX'
  host = localhost
  port = 8080
  photos = /srv/photos
  debug = on
  XSETUPX
  cat > shop.conf <<'XSETUPX'
  host = localhost
  port = 9090
  photos = /srv/photos
  debug = on
  timeout = 30
  XSETUPX
  mkdir -p site/css backup/css
  printf '<h1>Shop</h1>\n' | tee site/index.html > backup/index.html
  printf 'h1 { color: navy }\n' > site/css/main.css
  printf 'h1 { color: black }\n' > backup/css/main.css
  printf 'Contact us\n' > site/contact.html
---

## What changed?

Give the old file first, then the new one:

```run
diff shop.conf.old shop.conf
```

```output
2c2
< port = 8080
---
> port = 9090
4a5
> timeout = 30
```

`<` marks lines of the first file, `>` lines of the second. The rest says where: `2c2` means that line 2
changed, `4a5` that after line 4 a line was added, which is line 5 in the new file. A `d` stands for
deleted. If the files are the same, `diff` prints nothing.

## Easier to read

`-u` gives the format known from `git`: `-` for removed, `+` for added, and a few unchanged lines around
them.

```run
diff -u shop.conf.old shop.conf
```

```output
--- shop.conf.old	…
+++ shop.conf	…
@@ -1,4 +1,5 @@
 host = localhost
-port = 8080
+port = 9090
 photos = /srv/photos
 debug = on
+timeout = 30
```

Add `--color` to see it in colour, or `--color=always | less -R` if it's long. Saved to a file, this
output is a patch: the command `patch` makes the same change to another copy.

`-y` puts both files side by side. `|` marks changed lines, `<` and `>` lines that only one file has:

```run
diff -y -W 60 shop.conf.old shop.conf
```

```output
host = localhost		host = localhost
port = 8080		     |	port = 9090
photos = /srv/photos		photos = /srv/photos
debug = on			debug = on
			     >	timeout = 30
```

## Compare folders

`-r` goes through all folders, and `-q` only names the files that differ:

```run
diff -rq backup site
```

```output
Only in site: contact.html
Files backup/css/main.css and site/css/main.css differ
```

Without `-q` you see the changes in each file as well.

## Ignore what doesn't matter

`-w` ignores all spaces and tabs, `-B` empty lines, and `-i` upper and lower case. If every single line
seems to differ although it looks the same, one file probably has Windows line endings:
`--strip-trailing-cr` ignores those.

## Compare the output of commands

`<( )` stands in for a file, so nothing needs to be saved first:

```run
diff <(ls backup) <(ls site)
```

```output
0a1
> contact.html
```

Two lists that are in a different order can be sorted on the way: `diff <(sort a.txt) <(sort b.txt)`.

## In scripts

The exit status is 0 when the files are the same, 1 when they differ and 2 when something went wrong,
such as a missing file. In an `if`, you only need the answer, not the output:

```run
if ! diff -q shop.conf.old shop.conf > /dev/null; then
  echo "the settings have changed"
fi
```

```output
the settings have changed
```

`cmp -s` does the same faster, for any kind of file.

## Usual mistakes

- **The two files are the wrong way round.** Then everything added seems to be removed. Old first, new
  second.
- **`set -e` stops the script at `diff`.** Finding a difference is exit status 1, which counts as a failure.
  Use `diff` in an `if`, or write `diff … || true`.
- **`\ No newline at end of file`** isn't a line of the file. It says that the last line above it has no
  line end. Some editors leave it out, and then this line counts as changed.
- **`Binary files a and b differ`**: `diff` shows lines only for text. For photos and programs, `cmp` tells
  where the first difference is.
