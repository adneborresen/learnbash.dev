---
title: Debug a Bash script
description: "Find the mistake in a script in a fixed order: read the message, check the syntax, watch it run with bash -x, look at the values."
category: Write better scripts
keywords: [script not working, bash -x, set -x, trace script, syntax check, troubleshoot shell script, print variables, shellcheck, line number of error]
related: [syntax/debugging, guides/pitfalls, guides/test-your-scripts, guides/strict-mode, guides/how-bash-reads-a-line]
exercises: [watch-it-think, spot-the-typo, report-is-wrong]
setup: |
  mkdir -p invoices
  printf 'x\n' > 'invoices/March 1041.txt'
  printf 'x\ny\n' > invoices/April.txt
  cat > count.sh <<'EOF'
  #!/bin/bash
  dir=$1
  total=0
  for f in "$dir"/*.txt; do
    lines=$(wc -l < $f)
    total=$(( total + lines ))
  done
  echo "$total lines"
  EOF
  cat > greet.sh <<'EOF'
  #!/bin/bash
  if [ -n "$1" ]; then
    echo "Hello, $1"
  else
    echo "Hello, stranger
  fi
  echo "Bye"
  EOF
  printf '#!/bin/bash\r\ncd invoices\r\nls\r\n' > windows.sh
---

A script does something else than you expect. Don't change things at random: each change you don't
understand adds a second problem. Go through these steps, and stop at the first one that shows you
the cause.

## 1. Read the message, the first one

```run
bash count.sh invoices
```

```output
count.sh: line 5: $f: ambiguous redirect
2 lines
```

It names the script, the line and the problem. If there are several messages, begin with the first.
The others are often consequences of it.

`sed -n` shows the line it's about:

```run
sed -n '5p' count.sh
```

```output
  lines=$(wc -l < $f)
```

If you don't understand the text after the last colon, look it up among the [error
messages](/reference/#errors).

No message doesn't mean no mistake. Look at the exit status of a command with `echo $?` directly
after it, and check that the script doesn't hide messages with `2> /dev/null`.

## 2. Check the syntax

`bash -n` reads a script without running it:

```run
bash -n greet.sh
```

```output
greet.sh: line 7: unexpected EOF while looking for matching `"'
```

Bash runs a script line by line, so without this check the lines before a syntax error have already
done their work.

The line number says where Bash gave up, not where the mistake is. Here the quote opened in line 5
is never closed. Bash took the rest of the script for text, met the next `"` in line 7, and was off
by one from there on. So look upwards from the line in the message for a missing `"`, `fi`, `done`
or `}`.

An editor with colours shows this at once: everything after the missing quote has the wrong colour.

[ShellCheck](/guides/test-your-scripts/) finds far more than `bash -n`, for example the unquoted
`$f` in `count.sh`. If you can install only one tool, install this one.

## 3. Watch it run

`bash -x` prints each command before it runs, after a `+`, with all values filled in:

```run
bash -x count.sh invoices
```

```output
+ dir=invoices
+ total=0
+ for f in "$dir"/*.txt
++ wc -l
+ lines=2
+ total=2
+ for f in "$dir"/*.txt
++ wc -l
count.sh: line 5: $f: ambiguous redirect
+ lines=
+ total=2
+ echo '2 lines'
2 lines
```

The first round worked, the second gave an empty `lines`. A second `+` means that the command ran
inside `$( )`.

Quotes in this output show where a word begins and ends. `+ rm 'March 1041.txt'` deletes one file,
`+ rm March 1041.txt` tries to delete two.

For a long script, switch it on only around the interesting part:

```sh
set -x
lines=$(wc -l < $f)
set +x
```

With this setting, each line also says where it comes from:

```run
PS4='+ line $LINENO: ' bash -x count.sh invoices 2>&1 | head -n 3
```

```output
+ line 2: dir=invoices
+ line 3: total=0
+ line 4: for f in "$dir"/*.txt
```

For root, Bash ignores a `PS4` that comes from outside. With `sudo`, set it inside the script.

## 4. Look at the values

If the trace is too much, print the one value you doubt. Put it in brackets, so that empty values
and stray spaces show, and send it to standard error, so that it doesn't end up in the result:

```sh
echo "f=[$f] total=[$total]" >&2
```

`declare -p` prints any variable exactly, also arrays, and shows characters you can't see:

```run
answer=$'yes\r'
declare -p answer
```

```output
declare -- answer=$'yes\r'
```

That's a carriage return, `\r`, at the end of the value. `echo "[$answer]"` would show `]yes`,
because it moves the `]` to the beginning of the line.

## 5. Make it smaller

Copy the script and delete everything that isn't needed to see the problem. Replace input files by
one line. Often you find the mistake while doing this. Otherwise you now have five lines to ask
somebody about, instead of two hundred.

Run the suspicious command on its own at the prompt, with the values from the trace:

```run
f='invoices/March 1041.txt'
wc -l < $f
wc -l < "$f"
```

```output
-bash: $f: ambiguous redirect
1
```

There it is: `$f` needs quotes, because the name contains a space.

## 6. Repair, then test again

```run
sed -i 's/< \$f/< "$f"/' count.sh
bash count.sh invoices
```

```output
3 lines
```

Change one thing at a time. If a change doesn't help, take it back.

## It works here, but not there

| Where it fails | Usual reason |
|---|---|
| On another computer | `#!/bin/sh` for a Bash script; an old Bash; a program that isn't installed |
| In cron | A short `PATH`, another folder, no terminal. See [cron](/guides/cron/) |
| With `sudo` | Another `PATH`, another home folder, other variables |
| Started by a colleague | A file that only you can read; a setting from your `~/.bashrc` |
| After editing on Windows | Invisible `\r` at the end of each line |

The last one gives puzzling messages, because the `\r` isn't visible in them:

```run
bash windows.sh
```

```output
windows.sh: line 2: cd: $'invoices\r': No such file or directory
windows.sh: line 3: $'ls\r': command not found
```

`cat -A` shows it as `^M`, and `sed` removes it:

```run
head -n 2 windows.sh | cat -A
sed -i 's/\r$//' windows.sh
bash windows.sh
```

```output
#!/bin/bash^M$
cd invoices^M$
 April.txt  'March 1041.txt'
```

## Prevent the next one

- Start scripts with `set -euo pipefail`: they stop where the mistake is, not twenty lines later.
  See [strict mode](/guides/strict-mode/).
- Run ShellCheck before you run the script.
- Write a few lines, try them, write the next few.
