---
title: "unexpected EOF while looking for matching"
description: A quote or bracket was opened and never closed. The mistake is often far above the line in the message.
category: Syntax errors
keywords: ["unexpected EOF while looking for matching `\"'", "unexpected EOF while looking for matching `''", "unexpected EOF while looking for matching `)'", "missing quote", "unterminated quoted string", "apostrophe in single quotes", "prompt changed to >"]
related: [syntax/quoting, syntax/command-substitution, errors/unexpected-end-of-file, guides/debug-a-script]
exercises: [spot-the-typo, get-your-prompt-back]
---

## What it means

EOF is the end of the file. Bash was looking for the second half of a pair, `"`, `'`, `)`, `}` or
`` ` ``, and arrived at the end of the script without finding it. The sign it wanted is in the message:

```run
cat > report.sh <<'END'
#!/bin/bash
echo "orders today: 12
END
bash report.sh
```

```output
report.sh: line 2: unexpected EOF while looking for matching `"'
```

The closing `"` is missing in line 2. Older versions add a second line,
`syntax error: unexpected end of file`. In `sh` on Debian and Ubuntu, the message is
`Unterminated quoted string`.

## The line in the message is often the wrong one

As soon as there are more quotes below, they are paired the wrong way round. Bash only notices that one
is left over at the end:

```run
cat > report.sh <<'END'
#!/bin/bash
echo "orders today: 12
echo "returns: 1"
echo "finished"
END
bash report.sh
```

```output
report.sh: line 4: unexpected EOF while looking for matching `"'
```

Line 4 is correct. The text that begins in line 2 ends at the first `"` of line 3. Start at the line in
the message and go up, until you find a line with an odd number of quotes. This command lists the lines
whose number of `"` is odd:

```run
awk -F '"' 'NF % 2 == 0 { print NR ": " $0 }' report.sh
```

```output
2: echo "orders today: 12
```

(`awk` splits each line at the quotes. An odd number of quotes makes an even number of parts.)

An editor with syntax colours shows it at a glance: from the mistake on, the colours are swapped.

## An apostrophe in single quotes

```run
cat > note.sh <<'END'
#!/bin/bash
echo 'The shop's new hours'
END
bash note.sh
```

```output
note.sh: line 2: unexpected EOF while looking for matching `''
```

The `'` in `shop's` ends the text. Between single quotes, nothing can protect it, not even a `\`. Use
double quotes:

```run
echo "The shop's new hours"
```

```output
The shop's new hours
```

If the text has to stay in single quotes, end it, write `\'`, and start it again:
`'The shop'\''s new hours'`. A `"` inside double quotes is possible with a backslash:
`echo "a 20\" screen"`.

## A bracket

`$(` needs a `)`, `${` a `}`, and `$((` needs two:

```run
cat > total.sh <<'END'
#!/bin/bash
total=$((12 + 1)
echo "finished"
END
bash total.sh
```

```output
total.sh: line 2: unexpected EOF while looking for matching `)'
```

With several in one line, count them. If a line gets hard to read, store the parts in variables first.

## In the terminal: only a >

If you leave a quote open at the prompt, there is no message. Bash shows `>` and waits for the rest:

```
$ echo "orders today
>
```

Type the missing quote and press Enter, or press Ctrl+C to give up the line.

The message does appear there when the text comes from elsewhere, for example from `bash -c` or `eval`:

```run
bash -c 'echo "orders'
```

```output
bash: -c: line 1: unexpected EOF while looking for matching `"'
```

## Usual mistakes

- **Curly quotes from a word processor or a web page.** For Bash, `“` and `”` are ordinary letters. If
  only one of the two was replaced, the other has no partner. [How to find and replace them](/guides/characters-and-bytes/#signs-that-you-cant-see)
- **A `'` in a comment** is harmless, since Bash ignores comments. But inside `$( … )` old versions
  stumble over it.
- **A backslash before the closing quote.** In `"C:\shop\"`, the last `"` doesn't count. Write
  `"C:\shop\\"`.
