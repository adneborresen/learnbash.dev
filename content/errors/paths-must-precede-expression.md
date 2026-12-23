---
title: "paths must precede expression"
description: The shell replaced your *.txt with the names of files before find saw it. Put the pattern in quotes.
category: Running commands
keywords: ["find: paths must precede expression", "possible unquoted pattern after predicate", "find: missing argument to `-exec'", "find: missing argument to", "find: unknown predicate", "find: Unknown argument to -type", "unknown primary or operator", "find wildcard not working", "find name pattern quotes", "find -name *.txt error"]
related: [commands/find, guides/find-step-by-step, syntax/glob, syntax/quoting, errors/no-matches-found, guides/wildcards-and-regular-expressions]
exercises: [lost-spreadsheet, do-it-to-each]
setup: |
  mkdir -p notes/old
  printf 'call Ben\n' > monday.txt
  printf 'order lamps\n' > tuesday.txt
  printf 'opening hours\n' > notes/shop.txt
  printf 'prices 2024\n' > notes/old/prices.txt
---

## What it means

`find` wants the folders first and then what to look for. After `-name`, it expects one pattern. Here it got two
names, and took the second one for a folder in the wrong place:

```run
find . -name *.txt
```

```output
find: paths must precede expression: `tuesday.txt'
find: possible unquoted pattern after predicate `-name'?
```

The second line has the right idea: quotes are missing. Before Bash starts a command, it replaces `*.txt` with the
matching names in the current folder. A Mac says `find: tuesday.txt: unknown primary or operator` here. `echo` in front
shows what `find` really got:

```run
echo find . -name *.txt
```

```output
find . -name monday.txt tuesday.txt
```

## Put the pattern in quotes

Then it arrives as you wrote it, and `find` does the comparing, in every folder:

```run
find . -name '*.txt' | sort
```

```output
./monday.txt
./notes/old/prices.txt
./notes/shop.txt
./tuesday.txt
```

This goes for `-iname` and `-path` too, and for every pattern with `*`, `?` or `[ ]`.

## Why it worked yesterday

Without quotes, the result depends on where you are:

| Files here that match | What happens |
|---|---|
| none | Bash leaves `*.txt` as it is, and it works by luck. (zsh says [`no matches found`](/errors/no-matches-found/)) |
| one | `find` searches for exactly this name. **No message, and most files are missing** |
| two or more | `paths must precede expression` |

The second case is the dangerous one. In this folder, only one file begins with `m`:

```run
touch notes/march.txt
find . -name m*.txt
find . -name 'm*.txt' | sort
```

```output
./monday.txt
./monday.txt
./notes/march.txt
```

The first command found one file, the second both.

## The folder is in the wrong place

There are quotes, and the message is still there? Then something else stands behind the tests. Often it's the folder:

```run
find -type f notes
```

```output
find: paths must precede expression: `notes'
find: possible unquoted pattern after predicate `-type'?
```

The order is `find FOLDER TESTS`:

```run
find notes -type f -name 's*'
```

```output
notes/shop.txt
```

It also happens with a variable that contains a space and has no quotes: `find . -name $name` becomes two words. Write
`find . -name "$name"`.

Several patterns need `-o`, which means "or": `find . -name '*.txt' -o -name '*.md'`.

## "missing argument to `-exec'"

`-exec` runs a command for what it found, and needs to know where that command ends. A plain `;` never arrives,
because it ends the line for Bash:

```run
find . -name '*.txt' -exec wc -w {} ;
```

```output
find: missing argument to `-exec'
```

With a backslash, `find` gets it. `\;` runs the command once for each file, `+` once for many together:

```run
find notes -name 's*' -exec wc -w {} \;
find notes -name 's*' -exec wc -w {} +
```

```output
2 notes/shop.txt
2 notes/shop.txt
```

There must be a space in front of `\;` and of `+`, and with `+`, the `{}` comes directly before it. Behind the end, the
line may go on.

## "unknown predicate"

A predicate is a test such as `-name`. `find` doesn't know this one:

```run
find . -nmae '*.txt'
```

```output
find: unknown predicate `-nmae'
```

- **A typing mistake**, as here, or two dashes: it's `-name`, not `--name`.
- **An option for another command.** In `find . -name '*.txt' -l`, the `-l` was meant for `ls`. For details, use
  `find . -name '*.txt' -ls`.
- **Another version.** `-printf` is an extra of GNU `find` that the one of a Mac doesn't have. It calls this
  `unknown primary or operator`, too.

`Unknown argument to -type` is about the letter after it: `f` stands for files, `d` for folders, `l` for links.

A dash copied from a website can be a longer one: `–name`. For `find`, that's not a test but a folder. So it says
`'–name': No such file or directory`, or, if another test comes first, `paths must precede expression`. Type the dash
again.

## Usual mistakes

- **`-delete` with a pattern without quotes.** Look first, with the same command and nothing behind the pattern. Then add
  `-delete` at the very end: `find . -name '*.tmp' -delete`.
- **Quotes around everything.** `find '. -name *.txt'` is a single, strange folder name. Only the pattern gets quotes.
- **`find *.txt`.** It lists the files that Bash found, and only those in this folder. `find` had nothing to do.
