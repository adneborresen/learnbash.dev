---
title: "No such file or directory"
description: There is nothing with exactly this name in exactly this place. Usually a typo, the wrong folder, or a name with spaces.
category: Files and permissions
keywords: ["cannot access", "cannot stat", "cannot open", "file not found", ENOENT, "file exists but not found", "tilde in quotes"]
related: [commands/pwd, commands/ls, commands/find, guides/filenames-with-spaces, errors/bad-interpreter]
exercises: [back-on-track, names-with-spaces, lost-spreadsheet]
setup: |
  mkdir -p shop/reports
  printf 'March: 41 orders\n' > shop/reports/march.txt
  printf 'ring the bank\n' > 'to do.txt'
  ln -s /srv/old/prices.csv prices.csv
  printf 'cat shop/reports/march.txt\r\n' > show.sh
---

## What it means

```run
cat reports/march.txt
```

```output
cat: reports/march.txt: No such file or directory
```

`cat` looked for exactly this path and found nothing. A path that doesn't start with `/` begins in the
folder where you are, so the same command works in one folder and fails in another.

## Look where you are and what's there

```run
pwd
ls
```

```output
/home/learner
 prices.csv   shop   show.sh  'to do.txt'
```

There is no `reports` here. Go through the path from the left and look at each part, or let `find`
search for the name:

```run
find . -name 'march*'
```

```output
./shop/reports/march.txt
```

Upper and lower case count: `March.txt` is another file. The surest way to a correct name is to type its
first letters and press Tab. If nothing is added, press Tab again: Bash then lists the names that fit,
if there are any.

## A name with spaces

```run
cat to do.txt
```

```output
cat: to: No such file or directory
cat: do.txt: No such file or directory
```

Without quotes, those are two names. The message shows it: it names only a piece of what you meant.

```run
cat 'to do.txt'
```

```output
ring the bank
```

## A ~ in quotes

`~` means your home folder, but only outside of quotes. Inside, it's an ordinary character:

```run
ls "~/shop"
ls ~/"shop"
```

```output
ls: cannot access '~/shop': No such file or directory
reports
```

In scripts, `"$HOME/shop"` works in quotes too.

## A file you want to create

The file may be new, but its folder has to exist:

```run
echo 'April: 38 orders' > shop/archive/april.txt
```

```output
-bash: shop/archive/april.txt: No such file or directory
```

```run
mkdir -p shop/archive
echo 'April: 38 orders' > shop/archive/april.txt
```

## You can see it, but it can't be opened

**A link that leads nowhere.** `ls` shows the link; what it points to is gone:

```run
cat prices.csv
readlink prices.csv
```

```output
cat: prices.csv: No such file or directory
/srv/old/prices.csv
```

**A character you can't see.** Scripts from Windows have an extra character at the end of each line, and
it becomes part of the last name:

```run
bash show.sh
```

```output
cat: 'shop/reports/march.txt'$'\r': No such file or directory
```

The `\r` in the message gives it away. Remove it from the whole file:

```run
sed -i 's/\r$//' show.sh
bash show.sh
```

```output
March: 41 orders
```

**A script or program that needs another one.** If `./deploy.sh` is there and still can't be started,
look at its first line. See [bad interpreter](/errors/bad-interpreter/), also for programs that aren't
scripts.

## Usual mistakes

- **A `/` too many at the start.** `/shop/reports` begins at the top, in the folder that contains all
  others; `shop/reports` begins where you are.
- **`cat *.csv` when nothing matches.** Bash leaves the pattern as it is, and `cat` looks for a file
  called `*.csv`.
- **A script or cron job that works only for you.** It starts in another folder. Use full paths, or `cd`
  to the right folder at its beginning.
