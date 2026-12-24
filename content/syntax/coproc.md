---
title: "coproc: talk to a program that keeps running"
description: "Start a program such as bc once, send it questions and read its answers in the same script. With the usual reason why it hangs, and how to avoid it."
category: Input and output
keywords: [coproc, coprocess, bash coproc example, two-way pipe, write to and read from a process, keep a program running, COPROC, stdbuf, buffered output, script hangs on read, interactive program from script]
related: [syntax/here-string, syntax/process-substitution, commands/mkfifo, syntax/background, syntax/pipe, commands/bc, commands/read, errors/bad-file-descriptor]
exercises: []
setup: |
  cat > order.csv <<'XSETUPX'
  lamp;3;19.95
  desk;1;249.00
  chair;4;79.50
  XSETUPX
---

## Ask, and get an answer

A pipe goes in one direction. With `coproc`, a program runs in the background, and your script can write to it **and** read from it. Here
it's `bc`, a calculator that answers each line with a result:

```run
coproc bc
echo "19.95 * 3" >&"${COPROC[1]}"
read -r total <&"${COPROC[0]}"
echo "$total"
```

```output
[1] …
59.85
```

(The line with `[1]` only appears when you type this at the prompt, not in a script.) Bash has put two numbers into the array `COPROC`.
They are *file descriptors*, the numbers of open connections: you **write** to `${COPROC[1]}` and **read** from `${COPROC[0]}`. It's the
same order as always, 0 for reading and 1 for writing, seen from your script.

`bc` is still there and waits for the next question. Like many programs, it runs until its input ends. So close your side:

```run
exec {COPROC[1]}>&-
sleep 1
```

```output
[1]+  Done                    coproc bc
```

The braces without a `$` belong to `exec`: they name the variable that holds the number to close. (`sleep` only gives `bc` the time to end.
[ShellCheck](/guides/test-your-scripts/) warns about this line with SC2093 and SC1083, but it's right.) When your script ends, the input is
closed too.

To wait for the program in a script, or to get its exit status, keep its process number from the start: `pid=$COPROC_PID` right after
`coproc`, and `wait "$pid"` at the end. When the program has ended, Bash deletes `COPROC_PID` and the array.

## A name of its own

In a script, give it a name that says what it does. A name works **only with braces** around the command:

```run
cat > invoice.sh <<'END'
#!/bin/bash
coproc CALC { bc; }
while IFS=';' read -r product count price; do
  echo "sum += $count * $price; $count * $price" >&"${CALC[1]}"
  read -r -t 5 line <&"${CALC[0]}" || exit 1
  echo "$product $line"
done < order.csv
echo "sum" >&"${CALC[1]}"
read -r -t 5 sum <&"${CALC[0]}" || exit 1
echo "total $sum"
END
bash invoice.sh
```

```output
lamp 59.85
desk 249.00
chair 318.00
total 626.85
```

`bc` was started once, not four times. It pays off with many small questions: 500 calculations took 0.01 seconds this way on our Ubuntu, and
0.8 seconds with a new `bc` for each. (For a sum like this one, [`awk`](/guides/awk-step-by-step/) alone would do.)

`-t 5` gives up after five seconds. Always write it in scripts, because a `read` without an answer waits for ever. Here is why that happens.

## It hangs: the answer is stuck in a buffer

Most programs collect their output when it doesn't go to a screen, and send some thousand characters at once. For a file that's faster.
Here it means that the program waits for your next question, and you wait for its answer. `tr` is such a program. It turns the point in each
price into a comma:

```run
cat > comma.sh <<'END'
#!/bin/bash
coproc COMMA { tr '.' ','; }
for price in 19.95 249.00 79.50; do
  echo "$price" >&"${COMMA[1]}"
  if read -r -t 2 text <&"${COMMA[0]}"; then
    echo "$price: $text"
  else
    echo "$price: no answer"
  fi
done
END
bash comma.sh
```

```output
19.95: 19,95
249.00: no answer
79.50: no answer
```

This machine runs Alpine Linux, where only the first line gets through. On Debian, Fedora and Ubuntu 24.04, not even that one does. (The
`tr` of Ubuntu 26.04 is another program, which answers at once.)

`stdbuf -oL` starts a program so that it sends each line at once:

```run
sed -i 's/tr/stdbuf -oL tr/' comma.sh
bash comma.sh
```

```output
19.95: 19,95
249.00: 249,00
79.50: 79,50
```

It has no effect on some programs. If a program has a way of its own, use that:

| Program | What to do |
|---|---|
| `bc`, `cat` | nothing, they answer at once |
| `awk` | On Debian and Ubuntu (`mawk`) `awk -W interactive`, on Fedora and Red Hat (`gawk`) `fflush()` after `print` |
| `sed`, `grep`, `jq` | `sed -u`, `grep --line-buffered`, `jq --unbuffered` |
| `python3` | `python3 -u` |
| `tr`, `cut`, `uniq` | `stdbuf -oL tr …`. It has no effect on the `cut` and `uniq` of Ubuntu 26.04 |

## A program that needs everything first

`sort` can't answer before it has seen the last line. So write everything, close the input, then read:

```run
cat > sorted.sh <<'END'
#!/bin/bash
coproc SORT { sort -t ';' -k 3 -n; }
exec {answers}<&"${SORT[0]}"
cat order.csv >&"${SORT[1]}"
exec {SORT[1]}>&-
cat <&"$answers"
END
bash sorted.sh
```

```output
lamp;3;19.95
chair;4;79.50
desk;1;249.00
```

The line with `answers` makes a copy of the connection. `sort` may end before you read, and then Bash has deleted the array `SORT`, and the
answers are lost. Your own copy stays open.

Don't do this with a program that answers line by line, such as `sed`. The connection holds only about 64 KB. When it's full of answers that
nobody reads, the program stops, then your script stops too, and both wait for ever.

## Do you need it?

| You want to | Use |
|---|---|
| ask one question | `total=$(bc <<< "19.95 * 3")`, a [here-string](/syntax/here-string/) |
| send everything and then read everything | a [pipe](/syntax/pipe/): `sort < order.csv \| while read …` |
| only read, and keep variables from the loop | [`< <(command)`](/syntax/process-substitution/) |
| connect programs that are started separately | a named pipe, with [`mkfifo`](/commands/mkfifo/) |
| ask the same program again and again | `coproc` |

`coproc` needs Bash 4, and closing with `{COPROC[1]}` needs 4.3. A Mac's own Bash is 3.2 and says `coproc: command not found`. `sh` doesn't have
it either, and Zsh uses the word in another way.

## Usual mistakes

- **`CALC: command not found`.** `coproc CALC bc` starts a program `CALC`. Write `coproc CALC { bc; }`, with the spaces and the semicolon.
- **The script hangs at `read`.** The answer is in a buffer, or there's none: `scale=2` alone makes `bc` print nothing, and an error such as
  `Divide by zero` goes to the screen. Read exactly as many lines as you get, and use `-t`.
- **`"${COPROC[1]}": Bad file descriptor`.** Either the program has ended, or you're in a [subshell](/syntax/subshell/): inside `( )`, and in a
  loop after a pipe, these numbers don't work. Copies do. Make one before: `exec {to}>&"${COPROC[1]}"`, then `echo … >&"$to"`.
- **`warning: execute_coproc: coproc [1234:CALC] still exists`.** Up to Bash 5.2, only one at a time is supported. A second one starts, but Bash
  loses track of the first: closing its input doesn't end it any more. End the first, or use named pipes. Bash 5.3 allows several.
- **`ssh` still asks for the password on the screen.** It reads passwords from the terminal and not from its input. Use a
  [key](/guides/ssh-keys/).
