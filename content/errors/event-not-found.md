---
title: "event not found"
description: "Bash took a ! in your line for a command from the history. Put the text in single quotes."
category: Running commands
keywords: ["bash: !: event not found", "zsh: event not found", "exclamation mark", "exclamation point", "password with !", "history expansion", "set +H"]
related: [syntax/quoting, commands/history, commands/echo]
exercises: [that-command-again]
---

## What it means

```run
echo "Paid!Thanks"
```

```output
-bash: !Thanks: event not found
```

In the terminal, `!` repeats earlier commands: `!grep` runs the last command that started with `grep`.
Double quotes don't switch that off. Bash looked for a command that starts with `Thanks`, didn't find
one, and ran nothing. In zsh, the shell of a Mac, the message is `zsh: event not found: Thanks`, and
single quotes help in the same way.

## Use single quotes

Between single quotes, every character is only itself:

```run
echo 'Paid!Thanks'
```

```output
Paid!Thanks
```

This is most often needed for passwords, web addresses and commit messages.

If you need a variable in the same text, keep that in double quotes and only the `!` in single ones. The
parts are written without a space between them:

```run
name=Ada
echo "Paid by $name"'!Thanks'
```

```output
Paid by Ada!Thanks
```

## A backslash doesn't quite work

Within double quotes, `\!` stops the search, but the backslash stays in the text:

```run
echo "Paid\!Thanks"
```

```output
Paid\!Thanks
```

Outside of quotes it works: `echo Paid\!Thanks` prints `Paid!Thanks`.

## Why it isn't always a problem

Bash leaves a `!` alone when a space, a tab, a `=` or the end of the line follows, and, since version
4.3, the closing double quote:

```run
echo "Paid! Thank you!"
```

```output
Paid! Thank you!
```

Older versions, such as the Bash 3.2 of a Mac, also fail for `echo "Thank you!"`, with
`!": event not found`.

In scripts, `!` has no such meaning at all, so the same line works in a file. That's also why a command
can work in a script and fail when you paste it into the terminal.

## Switch it off

If you never use `!`, turn it off for this shell, or for all new ones by adding the line to `~/.bashrc`:

```run
set +H
echo "Paid!Thanks"
```

```output
Paid!Thanks
```

`set -H` turns it on again.

## Usual mistakes

- **`!` found something.** If an earlier command matches, Bash runs it instead of complaining. It first
  prints the whole line with the replacement, which is the only warning.
- **`!!` in a text.** That's the previous command, whatever it was, so `echo "Sale!!"` prints that
  instead. Single quotes help here too.
