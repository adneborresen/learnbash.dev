---
title: "unbound variable"
description: "A script with set -u used a variable that was never set. A typo, a missing argument, or something that may really be missing."
category: Scripts
keywords: ["bash: $1: unbound variable", "parameter not set", "set -u", "set -euo pipefail", nounset, "undefined variable", "variable not set"]
related: [syntax/default-values, syntax/strict-mode, guides/strict-mode, commands/set, syntax/positional-parameters]
exercises: [a-name-that-isnt-set, a-sensible-default]
---

## What it means

Normally, a variable that was never set is just empty. After `set -u` (often as part of
`set -euo pipefail`), Bash treats it as a mistake and ends the script:

```run
cat > clean.sh <<'END'
#!/bin/bash
set -u
backup_dir=/tmp/shop-backup
echo "deleting $backup_dri/old"
echo "finished"
END
bash clean.sh
```

```output
clean.sh: line 4: backup_dri: unbound variable
```

The name in the message has a typo. Without `set -u`, the script would have gone on with `/old`. That's
exactly the kind of accident the option is there to prevent, so don't remove it. In `sh`, the message is
`parameter not set`.

## A missing argument

`$1: unbound variable` means that the script was started without its first argument:

```run
cat > greet.sh <<'END'
#!/bin/bash
set -u
echo "Hello, $1"
END
bash greet.sh
```

```output
greet.sh: line 3: $1: unbound variable
```

Check the number of arguments first, and tell people how to use the script:

```run
cat > greet.sh <<'END'
#!/bin/bash
set -u
if [ $# -lt 1 ]; then
  echo "usage: greet.sh NAME" >&2
  exit 2
fi
echo "Hello, $1"
END
bash greet.sh
bash greet.sh Ada
```

```output
usage: greet.sh NAME
Hello, Ada
```

## A variable that may be missing

Say what should happen then. These all work with `set -u`:

| Written | If `name` isn't set or is empty |
|---|---|
| `${name:-default}` | Use `default` this time |
| `${name:=default}` | Use `default` and keep it in `name` |
| `${name:-}` | Use an empty text |
| `${name:?message}` | Print the message and end the script |

```run
cat > start.sh <<'END'
#!/bin/bash
set -u
port=${PORT:-8080}
echo "port $port"
if [ -n "${DEBUG:-}" ]; then echo "debugging is on"; fi
END
bash start.sh
PORT=9000 DEBUG=1 bash start.sh
```

```output
port 8080
port 9000
debugging is on
```

Without the colon, `${name-default}` is used only if the variable isn't set at all. An empty value is
then kept.

## A list without entries

A single entry that doesn't exist is an error, an empty list as a whole isn't:

```run
cat > list.sh <<'END'
#!/bin/bash
set -u
files=()
echo "${#files[@]} files"
for file in "${files[@]}"; do echo "$file"; done
echo "${files[0]}"
END
bash list.sh
```

```output
0 files
list.sh: line 6: files[0]: unbound variable
```

Before Bash 4.4, `"${files[@]}"` fails too if the list is empty. This concerns every Mac, whose own Bash
is version 3.2. There, write `${files[@]+"${files[@]}"}`.

## A file that isn't yours

`source` runs another file with your settings, and that file may rely on empty variables. Some scripts
that activate a Python environment do. Switch the check off for that one line:

```sh
set +u
source venv/bin/activate
set -u
```

## Usual mistakes

- **A letter too many in a text.** In `"$name_backup"`, the variable is `name_backup`. Write
  `"${name}_backup"`.
- **It works by hand, but not in cron.** `DISPLAY`, your own exported variables and on some systems even
  `USER` aren't set there.
- **`set -u` in your terminal.** Then a typo in a command, or something your prompt or the Tab key uses,
  shows this message. `set +u` switches it off.
