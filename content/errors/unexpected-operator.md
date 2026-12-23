---
title: "[: ==: unexpected operator"
description: The script is written for Bash, but sh runs it, and that doesn't know == in [ ]. Use a single = or run the script with Bash.
category: Scripts
keywords: ["sh: 1: [: ==: unexpected operator", "unexpected operator", "[: =: unexpected operator", "sh: [[: not found", "dash unexpected operator", "unknown operand", "works in terminal but not in script", "bash == not working in sh", "[: x86_64: unexpected operator"]
related: [errors/unary-operator-expected, guides/bash-sh-zsh, syntax/shebang, syntax/compare-strings, errors/bad-substitution]
exercises: [compare-words, save-your-commands, works-here-not-there]
setup: |
  cat > open.sh <<'EOF'
  #!/bin/bash
  status=open
  if [ "$status" == open ]; then
    echo "the shop is open"
  else
    echo "the shop is closed"
  fi
  EOF
  chmod +x open.sh
---

## What it means

Take this script. It compares two texts, and should print "the shop is open":

```run
cat open.sh
```

```output
#!/bin/bash
status=open
if [ "$status" == open ]; then
  echo "the shop is open"
else
  echo "the shop is closed"
fi
```

Started with `sh` on Debian or Ubuntu, it prints this:

```
$ sh open.sh
open.sh: 3: [: open: unexpected operator
the shop is closed
```

`==` is an extra of Bash. In the standard, the sign for "equal" is a single `=`, and there `sh` is a small shell that knows
only the standard: dash. The number is the line. Between the colons stands the word where dash lost track. Here it's
the value on the left. If that is an empty variable without quotes, it's `==` itself: `[: ==: unexpected operator`.

Notice the last line. The script didn't stop. A test that fails like this counts as "no", so it took the wrong branch.

## Which shell runs the script?

The first line of the script says Bash, but `sh open.sh` overrules it. Look at what `sh` is:

```run
readlink -f /bin/sh
```

```output
/bin/busybox
```

On Debian and Ubuntu, the answer is `/usr/bin/dash`. This machine has BusyBox instead, which happens to accept `==`. On Fedora
and on a Mac, `sh` is Bash itself. That's why such a script can work for years, until somebody uses it on another system.

These are the usual ways to get `sh` without noticing:

- the instructions say `sh install.sh`, or you're used to typing that,
- the first line is `#!/bin/sh`, or there is none and another program than Bash starts the script,
- a cron job: its line is run by `sh`, unless the crontab has a line `SHELL=/bin/bash`,
- `RUN` in a Dockerfile, a `Makefile`, the scripts in the `package.json` of npm, `os.system()` in Python.

## Run it with Bash

If the script is meant for Bash, start it by its name, so that its first line counts, or name the shell yourself:

```run
./open.sh
bash open.sh
```

```output
the shop is open
the shop is open
```

In a Dockerfile, `SHELL ["/bin/bash", "-c"]` changes the shell for all `RUN` lines that follow, if the image has Bash. In
a `Makefile`, it's the line `SHELL := /bin/bash`.

## Or write what every shell understands

A single `=` works everywhere, in Bash too:

```run
sed -i 's/ == / = /' open.sh
sh open.sh
bash open.sh
```

```output
the shop is open
the shop is open
```

The `sed` command changes only the first `==` of each line, and also one inside `(( ))`. There it has to stay, because a
single `=` in `(( ))` sets a variable instead of comparing. So look at the script afterwards.

If there is more from Bash in the script, the next message follows. `[[: not found` is one of them. Then it's less work
to run it with Bash. A list of what `sh` doesn't have is in [Bash, sh and zsh](/guides/bash-sh-zsh/).

## It has a single =, and the message is still there

Then a variable is empty or contains a space, and has no quotes. dash uses the same words for that:

```
$ sh -c 'status=; [ $status = open ]'
sh: 1: [: =: unexpected operator
$ sh -c 'status="closed today"; [ $status = open ]'
sh: 1: [: closed: unexpected operator
```

BusyBox calls it `unknown operand`:

```run
sh -c 'status=; [ $status = open ]'
```

```output
sh: open: unknown operand
```

Put the variable in quotes, and it stays one single word, whatever is in it:

```run
sh -c 'status=; [ "$status" = open ] || echo "not open"'
```

```output
not open
```

In Bash, the same mistake is called [unary operator expected](/errors/unary-operator-expected/). That page shows how to find
out why the variable is empty.

## Usual mistakes

- **Changing `/bin/sh` to Bash for the whole system.** It repairs one script here and leaves the script broken everywhere
  else.
- **`===`**, from JavaScript. No shell knows it.
- **`=` for numbers.** `[ 07 = 7 ]` is false, because it compares texts. For numbers, use `-eq`.
