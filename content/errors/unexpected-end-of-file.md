---
title: "syntax error: unexpected end of file"
description: The script ended while an if, a loop, a function or a here-document was still open. Find the one without an end.
category: Syntax errors
keywords: ["unexpected end of file", "missing fi", "missing done", "missing }", "here-document delimited by end-of-file", "wanted EOF", "end of file unexpected"]
related: [errors/unexpected-token, errors/unexpected-eof-matching, syntax/here-document, guides/debug-a-script]
exercises: [spot-the-typo]
setup: |
  printf 'lamp,2\n' > orders.csv
  printf 'if [ -f orders.csv ]; then\r\n  echo "there are orders"\r\nfi\r\n' > windows.sh
---

## What it means

Everything that is opened in a script has to be closed: `if` with `fi`, `do` with `done`, `case` with
`esac`, `{` with `}`. Here the last line was reached and something was still open:

```run
cat > check.sh <<'END'
#!/bin/bash
if [ -s orders.csv ]; then
  echo "there are orders"

echo "finished"
END
bash check.sh
```

```output
check.sh: line 6: syntax error: unexpected end of file
```

The line number is that of the end, so it doesn't help. From version 5.3 on, Bash adds where the open
part begins: ``unexpected end of file from `if' command on line 2``. The `sh` of Debian and Ubuntu says
what it was waiting for: `end of file unexpected (expecting "fi")`.

## Find the open one

Count the words. The numbers in each pair have to be the same:

```run
grep -cw if check.sh
grep -cw fi check.sh
```

```output
1
0
```

Do the same with `do` and `done`, and with `case` and `esac`. (`grep` also counts words in comments and
texts.) A usual surprise is `else if`: it starts a second `if`, which needs its own `fi`. Write `elif`.

In a long script, indent every line inside an `if` or a loop. The first place where the indentation
doesn't fit is usually the right one. ShellCheck (`shellcheck check.sh`) names the line of the open `if`.

If a `done` or `}` follows later, Bash notices earlier and says [unexpected
token](/errors/unexpected-token/) instead.

## A } on the same line

`}` only counts at the beginning of a command. On one line, it needs a `;` in front of it:

```run
cat > greet.sh <<'END'
greet() { echo "hello" }
greet
END
bash greet.sh
```

```output
greet.sh: line 3: syntax error: unexpected end of file
```

Here `}` is only one more word for `echo`. This works:

```run
cat > greet.sh <<'END'
greet() { echo "hello"; }
greet
END
bash greet.sh
```

```output
hello
```

## A here-document without an end

The word that ends a here-document has to be alone on its line, without spaces before or after it. Here
it's indented:

```run
cat > mail.sh <<'END'
#!/bin/bash
if true; then
  cat <<EOF
Your order is on its way.
  EOF
fi
END
bash mail.sh
```

```output
mail.sh: line 6: warning: here-document at line 3 delimited by end-of-file (wanted `EOF')
mail.sh: line 7: syntax error: unexpected end of file
```

`EOF` was taken for text, and so was `fi`. The warning names the line where the here-document starts.
Put `EOF` at the very beginning of the line. With `<<-EOF`, tabs in front of it are allowed, but not
spaces.

## Everything looks right: a file from Windows

```run
bash windows.sh
```

```output
windows.sh: line 4: syntax error: unexpected end of file
```

Each line of this file ends with an invisible `\r`. Bash looks for `fi` and finds `fi\r`. `cat -A` shows
it as `^M`:

```run
cat -A windows.sh
```

```output
if [ -f orders.csv ]; then^M$
  echo "there are orders"^M$
fi^M$
```

```run
sed -i 's/\r$//' windows.sh
bash windows.sh
```

```output
there are orders
```

## Check before you run

`bash -n check.sh` reads the whole script without running anything. Without it, Bash runs the lines
before the open part, and stops in the middle of the work.
