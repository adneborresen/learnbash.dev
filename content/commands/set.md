---
title: set
description: Changes how the shell behaves, for example to stop at errors, or replaces its arguments.
category: Shell built-ins
keywords: ["set -e", "set -euo pipefail", "set -x", stop on error, shell options, debug a script]
usage: set [-eux] [-o OPTION] [--] [ARGUMENT]...
options:
  - flags: ["-e"]
    text: Stop the script as soon as a command fails (except in conditions, such as after if or before &&).
  - flags: ["-u"]
    text: Treat a variable that isn't set as an error instead of as empty text.
  - flags: ["-o"]
    arg: OPTION
    text: Turn on the option with this name, such as pipefail. Without a name, list all options.
  - flags: ["-x"]
    text: Show each command, with its variables filled in, before it runs.
  - flags: ["-v"]
    text: Show each line of the script as the shell reads it.
  - flags: ["-n"]
    text: Read the commands without running them, to find syntax errors.
  - flags: ["-a"]
    text: Export every variable that is set from now on.
  - flags: ["-f"]
    text: Leave * and ? as they are, instead of turning them into file names.
  - flags: ["-C"]
    text: Refuse to overwrite an existing file with >.
  - flags: ["-E"]
    text: Make functions and subshells inherit the trap on ERR.
  - flags: ["-m"]
    text: Turn on job control, as at the prompt, so that each background job gets its own process group.
  - flags: ["+x"]
    text: Stop showing the commands (turns -x off).
  - flags: ["+e"]
    text: Go on after a command fails (turns -e off).
  - flags: ["+u"]
    text: Treat variables that aren't set as empty text again (turns -u off).
  - flags: ["+a"]
    text: Stop exporting new variables automatically (turns -a off).
  - flags: ["+C"]
    text: Allow > to overwrite existing files again (turns -C off).
  - flags: ["+H"]
    text: Take away the special meaning of ! at the prompt, where it recalls earlier commands.
  - flags: ["+o"]
    arg: OPTION
    text: Turn off the option with this name.
related: [syntax/strict-mode, syntax/debugging, guides/debug-a-script, commands/shift, syntax/shopt]
exercises: [stop-at-the-first-error, a-name-that-isnt-set, failure-in-the-middle, watch-it-think]
setup: |
  printf 'desk 140\nlamp 25\n' > prices.txt
  cat > copy.sh <<'EOF'
  #!/bin/bash
  cp price-list.txt backup.txt
  echo "backup made"
  EOF
  cat > safe-copy.sh <<'EOF'
  #!/bin/bash
  set -euo pipefail
  cp price-list.txt backup.txt
  echo "backup made"
  EOF
---

## Make a script stop at the first problem

Normally a script goes on after a command fails, and then says something that isn't true:

```run
cat copy.sh
bash copy.sh
```

```output
#!/bin/bash
cp price-list.txt backup.txt
echo "backup made"
cp: cannot stat 'price-list.txt': No such file or directory
backup made
```

With `set -euo pipefail` as its second line, the same script stops:

```run
bash safe-copy.sh; echo "exit status: $?"
```

```output
cp: cannot stat 'price-list.txt': No such file or directory
exit status: 1
```

| Part | Stops when … |
|---|---|
| `-e` | a command fails |
| `-u` | a variable is used that was never set, such as a misspelt one |
| `-o pipefail` | any command of a pipeline fails, not only the last (together with `-e`) |

`-e` has gaps: it doesn't stop for a command after `if`, `while` or `!`, or before `&&` and `||`. It's a
safety net, not a replacement for checking what matters.

## See what a script does

`set -x` prints each command with its variables filled in, after a `+`. `set +x` stops it:

```run
item=lamp
set -x
grep "$item" prices.txt
set +x
```

```output
+ grep --color=auto lamp prices.txt
lamp 25
+ set +x
```

(`--color=auto` comes from an alias for `grep`.) A minus turns an option on, a plus turns it off.

For a whole script, you don't need to edit it: run `bash -x script.sh`.

## Replace the arguments

`set --` puts new values into `$1`, `$2` and so on. In a script, that's how you give defaults or add an
argument. At the prompt, it lets you try out lines that use `$1`:

```run
set -- lamp 25
set -- "$@" "in stock"
echo "$# arguments: a $1 costs $2, $3"
```

```output
3 arguments: a lamp costs 25, in stock
```

The `--` matters: without it, a value that starts with a dash would be taken for an option of `set`.

## Don't overwrite files by accident

After `set -C`, `>` refuses to replace a file. `>|` overwrites it on purpose:

```run
set -C
echo "chair 90" > prices.txt
set +C
```

```output
-bash: prices.txt: cannot overwrite existing file
```

## Which options are on?

```run
set -o | grep -E 'errexit|nounset|pipefail'
```

```output
errexit        	off
nounset        	off
pipefail       	off
```

Every one-letter option has a name too: `set -e` is `set -o errexit`. More switches are under
[`shopt`](/syntax/shopt/).

## Usual mistakes

- **Typing `set -e` at the prompt.** The terminal closes at the next command that fails. Use it in scripts
  only.
- **`set -e` in the `#!` line** (`#!/bin/bash -e`) is lost when somebody runs `bash script.sh`. Put it on a
  line of its own.
- **`set name=value`** doesn't set a variable; it changes `$1`. Write `name=value`.
- **`set` alone prints pages of text**: all variables and functions. For the exported variables, use `env`.
- **`set -x` shows passwords** that are in variables. Turn it off around such lines.
