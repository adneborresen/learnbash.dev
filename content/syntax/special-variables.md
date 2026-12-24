---
title: "Special variables: `$?`, `$$`, `$!`"
description: "The variables that Bash fills in by itself: exit status, arguments, process IDs, line numbers and more."
category: Variables and expansion
keywords: ["$?", "$$", "$!", "$#", "$@", "$0", "$_", "$-", dollar question mark, process id of the script, built-in variables, "process id of the last command", PIPESTATUS, LINENO]
related: [syntax/exit-status, syntax/positional-parameters, syntax/environment-variables, syntax/random, syntax/background]
exercises: [did-it-work, every-argument, wait-for-it]
---

## Overview

| Variable | What is in it |
|---|---|
| `$?` | The [exit status](/syntax/exit-status/) of the last command: 0 if it worked |
| `$1`, `$2`, … | The [arguments](/syntax/positional-parameters/) of the script or function |
| `$#` | How many arguments there are |
| `"$@"` | All arguments, each as its own word |
| `$0` | The name the script was started with |
| `$$` | The process ID of this shell |
| `$!` | The process ID of the last command started [with `&`](/syntax/background/) |
| `$_` | The last argument of the command before |
| `$-` | The options that are switched on in this shell |

You can read these, but not assign a value to them. Only the arguments can be changed, with `set --` and
`shift`.

## Did it work: `$?`

```run
ls missing.csv
echo "status: $?"
```

```output
ls: cannot access 'missing.csv': No such file or directory
status: 2
```

Every command changes `$?`, also `echo`. Copy it if you need it twice: `status=$?`.

## In a script: `$0`, `$#`, `"$@"`

```run
cat > pack.sh <<'END'
#!/bin/bash
if [ "$#" -eq 0 ]; then
  echo "Usage: $0 FILE..." >&2
  exit 2
fi
echo "packing $# files:"
printf '  %s\n' "$@"
END
bash pack.sh
bash pack.sh lamp.png "desk lamp.png"
```

```output
Usage: pack.sh FILE...
packing 2 files:
  lamp.png
  desk lamp.png
```

`$0` contains the path as well: `./pack.sh` for a script started that way. `${0##*/}` is only the name.

## Process IDs: `$$` and `$!`

`$!` lets you deal with a background command later, for example to stop it:

```run
cat > limited.sh <<'END'
sleep 100 &
helper=$!
echo "the helper is running"
kill "$helper"
wait "$helper"
echo "it ended with status $?"
END
bash limited.sh 2> /dev/null
```

```output
the helper is running
it ended with status 143
```

`$$` is the ID of the script itself. Older scripts use it for the names of temporary files, as in
`/tmp/import.$$`. That can be guessed; [`mktemp`](/commands/mktemp/) is safer.

## The last argument: `$_`

Handy at the prompt:

```run
mkdir -p exports/2026/march
cd "$_"
pwd
```

```output
/home/learner/exports/2026/march
```

Alt+. (Alt and the dot) types the last argument of the line before, so that you can see it.

## More that Bash knows

These have ordinary names:

| Variable | What is in it |
|---|---|
| `$RANDOM` | A [random number](/syntax/random/) from 0 to 32767 |
| `$SECONDS` | Seconds since the shell or script started |
| `$LINENO` | The number of the current line |
| `"${PIPESTATUS[@]}"` | The exit status of every part of the last [pipe](/syntax/pipe/) |
| `$PWD`, `$OLDPWD` | The current folder and the one before |
| `$BASH_VERSION` | The version of Bash |
| `$UID` | Your user number; 0 is root |
| `${BASH_SOURCE[0]}` | The file this line is in, also when it was loaded with `source` |
| `${FUNCNAME[0]}` | The function that is running |

`SECONDS` can be set back to 0, to measure one part of a script:

```sh
SECONDS=0
./import.sh
echo "The import took $SECONDS seconds"
```

## Usual mistakes

- **`$?` after `echo` or `if`** is the status of those, not of the command that you meant.
- **`$10`** is `$1` followed by a 0. Write `${10}`.
- **`$*` for all arguments** loses the borders between them. Use `"$@"`, with the quotes.
- **`$$` in brackets.** In `( … )` it's still the ID of the main shell. `$BASHPID` is that of the copy.
