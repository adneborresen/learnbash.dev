---
id: script-wont-start
title: The script won't start
kind: fix
level: Easy
topics: [permissions, variables]
check: state
edit: [low-stock.sh]
---

## Task

`~/low-stock.sh` lists the products that are running out. A message from Dana:

> I only added a line of explanation at the top, on my own laptop, and copied the script back. Now it
> won't start any more. I haven't touched the commands, I promise!

She hasn't. Repair it, so that these work again in your home folder:

```sh
./low-stock.sh        # everything with fewer than 10 left
./low-stock.sh 3      # everything with fewer than 3 left
```

It should print one line for each product, like this:

```
Blue mug: 4 left
```

The commands in the script and the data in `~/stock.csv` don't need a change.

## Hint 1

Start it and read the error message. After the first repair there will be another message, and it's
a different problem: the script itself is there, but something it names in its first line isn't.
What is really in that line? Not every character is visible.

## Hint 2

`ls -l low-stock.sh` shows a missing permission. `cat -A low-stock.sh` shows invisible characters:
every line should end in `$`, and nothing else. `sed -i 's/…$//' FILE` removes something from the end
of every line; a carriage return is written `\r`.

## Explanation

There are two problems, and the messages lead from one to the other.

**`Permission denied`.** `ls -l` shows `-rw-r--r--`: nobody may execute the file. Copying a file
through another system often loses that.

```sh
chmod u+x low-stock.sh
```

**`cannot execute: required file not found`.** The script is there, so which file is missing? The
program from its first line. That line looks right, but `cat -A` shows every character:

```
#!/bin/bash^M$
```

`$` marks the end of the line, and `^M` is a carriage return. Windows ends lines with a carriage return
and a line feed, Linux with only a line feed. So Linux looks for a program called `/bin/bash` plus an
invisible character, and there is none. Other versions of Bash say `bad interpreter` instead.

```sh
sed -i 's/\r$//' low-stock.sh
```

That removes it from the end of every line. The first line alone isn't enough: then the script starts,
but Bash reads the words `do` and `then` with the invisible character stuck to them, doesn't
recognise them, and reports a `syntax error`. In a variable it does the same quiet damage: `10` plus a
carriage return isn't a number.

`tr -d '\r' < old > new` and `dos2unix FILE` do the same job. To avoid the problem, set the editor on
the other machine to "LF" or "Unix" line endings.

**Running it with `bash low-stock.sh`** needs neither the permission nor the first line, so it's a quick
test of which part is broken. It isn't a repair: everybody who types `./low-stock.sh` still gets the
error.
