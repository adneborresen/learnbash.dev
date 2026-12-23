---
title: "ambiguous redirect"
description: "What follows > or < isn't exactly one file name. The variable is empty, or contains spaces, or a * matches several files."
category: Scripts
keywords: ["bash: $file: ambiguous redirect", "redirect to variable", "output to file with spaces", "empty file name", "> $log"]
related: [syntax/redirect-output, syntax/quoting, syntax/redirect-errors, errors/unbound-variable]
exercises: [keep-it-together, save-the-evidence]
setup: |
  printf 'lamp,2\n' > march.csv
  printf 'desk,1\n' > april.csv
---

## What it means

`>` and `<` need one file name after them. Bash replaced the variable first, and didn't get exactly one
word:

```run
echo 'started' > $logfile
```

```output
-bash: $logfile: ambiguous redirect
```

The message shows what you wrote, not the value. So look at that:

```run
declare -p logfile
```

```output
-bash: declare: logfile: not found
```

The command was not run, and no file was changed.

## The variable is empty or not set

That's the case above. Check the spelling, and whether it's set before this line. A variable from
another terminal or script isn't known here unless it was exported.

```run
logfile=shop.log
echo 'started' > "$logfile"
cat shop.log
```

```output
started
```

With quotes, an empty variable gives another message, `-bash: : No such file or directory`. The gap
between the colons is the empty name. In a script, `${name:?}` stops with a clearer one:

```run
cat > log.sh <<'END'
#!/bin/bash
echo 'started' > "${LOGFILE:?is not set}"
END
bash log.sh
```

```output
log.sh: line 2: LOGFILE: is not set
```

## The value contains a space

```run
logfile='my shop.log'
echo 'started' > $logfile
```

```output
-bash: $logfile: ambiguous redirect
```

Without quotes, that's two names. Put the variable in double quotes, always:

```run
echo 'started' > "$logfile"
ls *.log
```

```output
'my shop.log'   shop.log
```

A date is a popular trap, because the output of `date` contains spaces. Choose a format without them:

```run
echo 'started' > $(date).log
echo 'started' > "shop-$(date +%F).log"
```

```output
-bash: $(date).log: ambiguous redirect
```

## A * that matches several files

```run
sort < *.csv
```

```output
-bash: *.csv: ambiguous redirect
```

`<` takes one file. Give the names to the program itself, or put the files together first:

```run
sort *.csv
cat *.csv | sort
```

```output
desk,1
lamp,2
desk,1
lamp,2
```

## A mistyped 2>&1

`2>&1` is written without spaces. In `2>& $file` or `>& $file`, the same rules apply to the variable.
For both outputs in one file, write:

```sh
./backup.sh > "$logfile" 2>&1
```

## Usual mistakes

- **It worked in another shell.** `zsh` and most versions of `sh` don't split the name after `>`, so
  they write to `my shop.log` even without quotes. With quotes, all do the same.
- **The script goes on.** Only this command isn't run. If its output matters, add `|| exit 1`.
