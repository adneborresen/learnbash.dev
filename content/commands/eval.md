---
title: eval
description: Joins its arguments into one line and runs it as a command. Dangerous with text from elsewhere.
category: Shell built-ins
keywords: [run a string as a command, execute a variable, command in a variable, dynamic command, ssh-agent]
usage: eval [TEXT]...
options: []
related: [syntax/arrays, guides/how-bash-reads-a-line, syntax/parameter-expansion, guides/pitfalls]
exercises: []
setup: |
  mkdir -p 'spring sale'
  printf 'lamp\n' > 'spring sale/items.txt'
---

## What it does

Bash reads a line, fills in the variables and runs it. `eval` makes it read the result once more, as if you had typed
it:

```run
count='ls -d * | wc -l'
$count
eval "$count"
```

```output
ls: cannot access '|': No such file or directory
ls: cannot access 'wc': No such file or directory
...
1
```

Without `eval`, the `|` comes out of the variable too late to connect commands: `ls` takes it for a file name.

## Where you meet it

Some programs print shell commands that prepare your session, and their manual tells you to `eval` them:

```sh
eval "$(ssh-agent -s)"        # sets SSH_AUTH_SOCK and SSH_AGENT_PID
eval "$(dircolors -b)"        # sets LS_COLORS
```

That's fine: the text comes from a program you trust. Always put the double quotes around it.

## Why to avoid it

`eval` runs whatever is in the text. If a part comes from a person, a file name or a file, that part can be a command:

```run
name='lamp; echo I could have deleted everything'
eval "echo Searching for $name"
```

```output
Searching for lamp
I could have deleted everything
```

Quoting inside the text doesn't help, because the value can contain quotes as well. Nearly always, there's something
better.

## What to use instead

**A command with its options in a variable:** use an array. Each item stays one word, spaces included.

```run
cmd=(ls -1 "spring sale")
cmd+=(--reverse)
"${cmd[@]}"
```

```output
items.txt
```

**A command to run later, or several joined by `|`:** use a function.

```run
count_files() { ls -d * | wc -l; }
count_files
```

```output
1
```

**A variable whose name is in another variable:** `${!name}`, or better a lookup table.

```run
lamp=25
item=lamp
echo "${!item}"
```

```output
25
```

**Choosing between commands:** use `case`, which only accepts the words you list.

## Usual mistakes

- **`eval $text` without quotes**: spaces and `*` are changed before `eval` sees them. Write `eval "$text"`.
- **`eval` to get rid of quotes in a variable**, such as `opts='-l "my file"'`. That's the sign that you want an
  array.
- **When there's no way around it**, prepare each value with `printf '%q'`, which adds the backslashes that make it
  harmless: `eval "$(printf 'copy=%q' "$name")"`.
