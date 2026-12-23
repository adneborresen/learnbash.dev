---
title: printenv
description: Prints the value of an environment variable, as the programs you start will see it.
category: Shell built-ins
keywords: [show environment variable, print PATH, value of a variable, is the variable exported, list environment variables, check environment, print all variables]
usage: printenv [OPTION]... [NAME]...
options:
  - flags: ["-0", "--null"]
    text: End each value with a zero byte instead of a new line, for values that contain line breaks.
related: [commands/env, commands/export, syntax/environment-variables, commands/echo, howto/check-if-a-variable-is-set]
exercises: [pass-it-on, works-here-not-there]
setup: |
  cat > import.sh <<'SCRIPT'
  #!/bin/bash
  for name in DB_HOST DB_USER; do
    if ! printenv "$name" > /dev/null; then
      echo "$name is missing" >&2
      exit 1
    fi
  done
  echo "importing orders from $DB_HOST"
  SCRIPT
---

## Print one variable

Write the name without a `$`:

```run
printenv HOME
```

```output
/home/learner
```

With several names you get one line for each value, in the order you asked for:

```run
printenv USER SHELL LANG
```

```output
learner
/bin/bash
C.UTF-8
```

Without a name, `printenv` lists all variables, like [`env`](/commands/env/).

`PATH` is easier to read with one folder on each line. `tr` turns the colons into line breaks:

```run
printenv PATH | tr ':' '\n'
```

```output
/usr/local/sbin
/usr/local/bin
/usr/sbin
/usr/bin
/sbin
/bin
```

## Do my programs get this variable?

`echo "$RATE"` asks your shell. `printenv` is a program of its own, so it only knows what it was given. That
makes it an honest test:

```run
RATE=19
echo "$RATE"
printenv RATE
export RATE
printenv RATE
```

```output
19
19
```

The first `printenv` printed nothing, because `RATE` wasn't exported. Any other program would have missed it too.

## What do others get?

The variables aren't the same everywhere. Put the command where the question is:

| Command | Shows the variable as |
|---|---|
| `sudo printenv PATH` | `sudo` passes it on |
| `ssh web01 printenv PATH` | a command on the other machine gets it |
| `docker exec shop printenv DB_HOST` | a command in the container `shop` gets it |

For cron, let a job write the list to a file. This is the line for `crontab -e`:

```sh
* * * * * printenv | sort > "$HOME/cron-env.txt"
```

After a minute, compare it with yours: `diff ~/cron-env.txt <(printenv | sort)`. Then delete the job and the file. Such
a list often contains passwords.

## In scripts

`printenv` fails when a variable isn't there. A script can check what it needs before it starts:

```run
cat import.sh
export DB_HOST=db01
bash import.sh
DB_USER=shop bash import.sh
```

```output
#!/bin/bash
for name in DB_HOST DB_USER; do
  if ! printenv "$name" > /dev/null; then
    echo "$name is missing" >&2
    exit 1
  fi
done
echo "importing orders from $DB_HOST"
DB_USER is missing
importing orders from db01
```

A variable that is set but empty counts as there: `printenv` prints an empty line and succeeds. To refuse empty values
as well, use [`${name:?message}`](/syntax/default-values/).

## Usual mistakes

- **`printenv $HOME`** looks for a variable called `/home/learner` and prints nothing. Leave out the `$`.
- **Nothing is printed, but `echo` shows a value.** The variable isn't exported. `export NAME` changes that.
- **Values in the wrong order.** With several names, a missing one leaves no empty line, so the values after it move up.
  In scripts, ask for one name at a time.
- **On a Mac**, `printenv` takes only one name.
- **Trying to set something with it.** It only prints. To set a variable for your programs, use
  [`export`](/commands/export/).
