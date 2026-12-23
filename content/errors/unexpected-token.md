---
title: "syntax error near unexpected token"
description: Bash read a word or sign that can't come at this point. The mistake is there or just before it.
category: Syntax errors
keywords: ["unexpected token `('", "unexpected token `newline'", "unexpected token `fi'", "unexpected token `done'", "unexpected token `then'", "$'do\\r'", "Syntax error: \"(\" unexpected", "parse error near"]
related: [guides/debug-a-script, syntax/quoting, syntax/if, syntax/for-loop, errors/unexpected-end-of-file]
exercises: [spot-the-typo]
setup: |
  printf 'lamp,2\n' > orders.csv
  printf 'for file in *.csv\r\ndo\r\n  echo "$file"\r\ndone\r\n' > list.sh
  printf '<!DOCTYPE html>\n<title>Page not found</title>\n' > install.sh
---

## What it means

Bash reads a command completely before it runs it. Here it stopped at a sign that makes no sense in this
place, and ran nothing:

```run
echo report (final).txt
```

```output
-bash: syntax error near unexpected token `('
```

The token is between the marks: a word like `done`, or a sign like `(`. It isn't always what's wrong.
Often something before it is missing. The next sections go by token.

In `sh` on Debian and Ubuntu, the message is `Syntax error: "(" unexpected`, in zsh `parse error near`.
If the `(` in your script belongs to a list, as in `files=(a b)`, `sh` is the mistake: unlike Bash, it
has no lists. Start the script with `bash`.

## ( and other special signs in text

Brackets, `&`, `;`, `<`, `>` and `|` mean something to Bash. In a text or a file name, put them in
quotes:

```run
echo 'report (final).txt'
```

```output
report (final).txt
```

Web addresses contain `&` and sometimes `(`, so always quote them.

## newline

The line ended while something was still missing. After `>` or `<` comes a file name:

```run
echo done >
```

```output
-bash: syntax error near unexpected token `newline'
```

It also happens when you copy an example with a placeholder: in `ssh <server>`, `<` and `>` aren't meant
to be typed.

## fi, then, else, done or do

One of the words before it is missing, or the `;` or new line in front of that. `then` and `do` have to
be at the beginning of a command:

```run
cat > check.sh <<'END'
#!/bin/bash
if [ -f orders.csv ]
  echo "there are orders"
fi
END
bash check.sh
```

```output
check.sh: line 4: syntax error near unexpected token `fi'
check.sh: line 4: `fi'
```

Line 4 is fine. `then` is missing in line 2, but Bash notices only when `fi` comes without it:

```run
cat > check.sh <<'END'
#!/bin/bash
if [ -f orders.csv ]; then
  echo "there are orders"
fi
END
bash check.sh
```

```output
there are orders
```

The complete forms are:

```sh
if COMMAND; then COMMANDS; fi
for name in WORDS; do COMMANDS; done
while COMMAND; do COMMANDS; done
```

There must also be a command between them: a comment alone isn't enough, and gives the same message. If
there's nothing to do yet, write `:`, a command that does nothing.

If the words are all there, check the order: an inner loop has to end before the outer one. Indenting
the lines makes that visible.

## ; or ;;

There is one too many. After `then`, `do` and `&` there is no `;`:

```run
if true; then; echo "yes"; fi
```

```output
-bash: syntax error near unexpected token `;'
```

## { or }

`{` needs a space after it, and `}` a `;` or a new line before it. A function can't be empty either:

```run
greet() {echo "hello"; }
greet() { }
```

```output
-bash: syntax error near unexpected token `{echo'
-bash: syntax error near unexpected token `}'
```

This is right: `greet() { echo "hello"; }`.

## $'do\r'

```run
bash list.sh
```

```output
list.sh: line 2: syntax error near unexpected token `$'do\r''
list.sh: line 2: `do'
```

The script was written on Windows. Each line ends with an extra character, `\r`, which makes `do`
another word. Remove it from the whole file:

```run
sed -i 's/\r$//' list.sh
bash list.sh
```

```output
orders.csv
```

`dos2unix list.sh` does the same, where it's installed. Set your editor to line ends of the kind "LF".

## In the first line of a downloaded script

```run
bash install.sh
head -n 2 install.sh
```

```output
install.sh: line 1: syntax error near unexpected token `newline'
install.sh: line 1: `<!DOCTYPE html>'
<!DOCTYPE html>
<title>Page not found</title>
```

That's a web page, not a script. The address was wrong, or it leads to a page about the file. Look at a
script before you run it, and use `curl -f`, which fails instead of saving an error page.

## Find it without running the script

`bash -n SCRIPT` only checks the syntax. ShellCheck (`shellcheck SCRIPT`, if it's installed) also says
what's probably missing.
