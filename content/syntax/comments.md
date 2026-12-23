---
title: "Comment: `#`"
description: "Bash ignores everything from a # to the end of the line: notes for people, or lines switched off for a while."
category: Basics
keywords: [hash, number sign, pound, note in a script, comment out, multi-line comment, block comment, comment multiple lines]
related: [syntax/shebang, syntax/quoting, syntax/here-document, guides/script-template]
exercises: []
---

## Write a note

Bash ignores a `#` and everything after it, up to the end of the line. A comment can have a line of its
own or follow a command.

```run
# Say hello before the backup starts
echo "Backup of the shop"   # goes to the log
```

```output
Backup of the shop
```

## Switch a line off

Put a `#` in front of a command to keep it in the script without running it. This is called commenting
it out, and it's a quick way to find out which line causes a problem.

```run
cat > nightly.sh <<'END'
echo "copying"
# echo "sending mail"
echo "done"
END
bash nightly.sh
```

```output
copying
done
```

## Several lines

Bash has no special sign for a block of comments. Put a `#` in front of every line; most editors have a
key for it (Ctrl+/ in many of them).

Some scripts use a here-document that nobody reads instead:

```run
: <<'END'
None of these lines
is run.
END
echo "this one is"
```

```output
this one is
```

`:` is a command that does nothing. The quotes around `END` matter: without them, Bash would still
run a `$(…)` in the text.

## When `#` isn't a comment

Only a `#` at the start of a word begins a comment. In the middle of a word, in quotes or after a
backslash it's an ordinary character.

```run
echo room#5
echo "Order #1042"
echo Order #1042
```

```output
room#5
Order #1042
Order
```

The last line shows the risk: the number has disappeared, without a message.

## What to write

Say why, not what. The command already says what happens.

```sh
# Bad: the line below says the same
# Delete files older than 30 days
find backups -name '*.tar.gz' -mtime +30 -delete

# Good: the reason isn't in the command
# The contract says we keep backups for 30 days
find backups -name '*.tar.gz' -mtime +30 -delete
```

At the top of a script, say in one or two lines what it's for and how to call it.

## Usual mistakes

- **An unquoted `#` in a value.** `colour=#ff0000` works, because the `#` is inside a word, but
  `echo #ff0000` prints an empty line. Write `'#ff0000'`.
- **A comment after a backslash.** `\` continues a line only when it's the very last character. Put the
  comment on the line above. More about this on
  [line continuation](/syntax/line-continuation/).
- **`zsh: command not found: #`** on a Mac. Zsh doesn't accept comments at the prompt by default, only
  in scripts. `setopt interactive_comments` turns them on.
- **Taking the first line for a comment.** `#!/bin/bash` starts with `#`, but it decides which program
  runs the script: see [shebang](/syntax/shebang/).
