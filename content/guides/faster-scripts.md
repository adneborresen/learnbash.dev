---
title: Make a slow script faster
description: "Find the slow line of a Bash script, then replace loops that start a program for every line, use what's built in, and know what isn't worth it."
category: Write better scripts
keywords: [bash performance, slow bash script, script takes too long, speed up script, optimise shell script, profile bash script, bash loop slow, while read slow, avoid subshell, xtrace timing]
related: [howto/measure-the-time, commands/time, guides/awk-step-by-step, guides/parallel, syntax/parameter-expansion, guides/bash-or-python]
exercises: [parts-of-a-path, add-it-up, do-it-to-each]
setup: |
  awk 'BEGIN {
    split("Ines Dahl,Karim Aziz,Mei Tan,Lotte Berg,Jonas Lind", name, ",")
    for (i = 1; i <= 15; i++) print name[i % 5 + 1] "," i % 4 + 1 "," 10 + i * 7 % 90 > "orders.csv"
    for (i = 1; i <= 1000; i++) print name[i * 7 % 5 + 1] "," i % 4 + 1 "," 10 + i * 7 % 90 > "year.csv"
    for (i = 1; i <= 3000; i++) print "P" 1000 + i ",item " i > "products.csv"
    for (i = 1; i <= 25; i++) print "P" 1000 + i * 113 > "wanted.txt"
  }'
  mkdir -p photos
  for i in {101..125}; do : > "photos/lamp-$i.jpg"; done
  cat > slow.sh <<'XSETUPX'
  #!/usr/bin/env bash
  # First name in capitals, and the value of each order.
  while IFS=, read -r name pieces price; do
    short=$(echo "$name" | sed 's/ .*//' | tr '[:lower:]' '[:upper:]')
    value=$(( pieces * price ))
    echo "$short $value"
  done < orders.csv
  XSETUPX
  printf '#!/bin/bash\nsleep 2\necho "$1: fine"\n' > check-shop.sh
---

Most scripts are fast enough, and most lines of a slow script are too. Usually there's one place where the time
goes, and usually it's one of these two: the script **waits** for something, or it **starts a small program
thousands of times**.

Starting a program takes about a thousandth of a second on an ordinary computer. Once, that's nothing. In a loop
over 100,000 lines it's minutes. The machine on this page runs inside your browser and needs much longer for it, so
you'll notice the difference with 15 lines already.

## Measure first

This script turns 15 orders into a short list. How long does it take?

```run
cat slow.sh
time bash slow.sh > slow.txt
head -n 3 slow.txt
```

```output
#!/usr/bin/env bash
# First name in capitals, and the value of each order.
while IFS=, read -r name pieces price; do
  short=$(echo "$name" | sed 's/ .*//' | tr '[:lower:]' '[:upper:]')
  value=$(( pieces * price ))
  echo "$short $value"
done < orders.csv

real	0m…s
user	0m…s
sys	0m…s
KARIM 34
MEI 72
LOTTE 124
```

- **`real` is much more than `user` and `sys` together:** the script waits, for a server, a disk or a `sleep`. Then
  go to [doing several things at once](#waiting-do-it-side-by-side).
- **They're about the same:** the processor has work to do. `sys` is large when many programs are started, because
  the system has to create and remove each of them.

### Which line is it?

`bash -x` prints every command before it runs. With the time and the line number in front of each, a few lines of
[`awk`](/guides/awk-step-by-step/) can add up how long each line of the script took:

```run
cat > slowest.sh <<'EOF'
#!/usr/bin/env bash
# slowest.sh SCRIPT: the three lines of SCRIPT that take the most time
trace=$(mktemp)
trap 'rm -f -- "$trace"' EXIT
export LC_ALL=C PS4='+ $EPOCHREALTIME $LINENO '
bash -x "$@" 2> "$trace" > /dev/null
echo "+ $EPOCHREALTIME end" >> "$trace"
awk '
  $1 ~ /^\++$/ {
    if (line) spent[line] += $2 - last
    last = $2; line = $3
  }
  END { for (l in spent) printf "%.2f s in line %d\n", spent[l], l }
' "$trace" | sort -rn | head -n 3
EOF
bash slowest.sh slow.sh
```

```output
… s in line 4
… s in line …
… s in line …
```

Line 4 takes most of the time. The rest of the script could be twice as fast and nobody would notice.

`slowest.sh` really runs the script, with everything it does. Don't try it on one that deletes or sends something.

(The time belongs to the line that was printed last, so a line that starts a `$( )` adds a little to the one before
it. The `end` that is added to the list gives the last command its time too. `EPOCHREALTIME` needs Bash 5, and as root
Bash ignores a `PS4` from outside.)

## Use what is built in

Line 4 starts `sed` and `tr` for each order, and a copy of the shell for each part of the pipe. Bash can do the same
without starting anything:

```run
cat > better.sh <<'END'
#!/usr/bin/env bash
while IFS=, read -r name pieces price; do
  short=${name%% *}
  value=$(( pieces * price ))
  echo "${short^^} $value"
done < orders.csv
END
time bash better.sh > better.txt
cmp slow.txt better.txt && echo "same result"
```

```output

real	0m…s
user	0m…s
sys	0m…s
same result
```

Always compare the results. A script that is fast and wrong is no progress.

The usual candidates, when they're **inside a loop**:

| Instead of | Write |
|---|---|
| `$(basename "$f")` | `${f##*/}` |
| `$(basename "$f" .jpg)` | `f=${f##*/}`, then `${f%.jpg}` |
| `$(dirname "$f")` | `${f%/*}`, if there's a `/` in it |
| `$(echo "$line" \| cut -d , -f 2)` | `IFS=, read -r name pieces price` in the loop |
| `$(echo "$t" \| tr a-z A-Z)` | `${t^^}` |
| `$(echo "$t" \| sed 's/a/b/g')` | `${t//a/b}` |
| `$(expr "$n" + 1)` | `$(( n + 1 ))` |
| `echo "$t" \| grep -q lamp` | `[[ $t == *lamp* ]]` |
| `$(cat file)` | `$(< file)` |
| `$(date +%F)` | Once, before the loop |

```run
time for f in photos/*.jpg; do basename "$f" .jpg; done > names1.txt
time for f in photos/*.jpg; do
  f=${f##*/}
  echo "${f%.jpg}"
done > names2.txt
cmp names1.txt names2.txt && echo "same result"
```

```output

real	0m…s
user	0m…s
sys	0m…s

real	0m…s
user	0m…s
sys	0m…s
same result
```

These forms are explained in [parameter expansion](/syntax/parameter-expansion/). `${t^^}` needs Bash 4, so it doesn't
work with the [old version](/guides/bash-versions/) on macOS.

## One program for the whole file

Bash is made for starting programs, not for reading long files. With thousands of lines, a loop takes its time even
if it starts nothing. Here are the orders of a year, 1000 lines, first with the better loop, then with one `awk`:

```run
sed 's/orders.csv/year.csv/' better.sh > year.sh
time bash year.sh > year1.txt
time awk -F , '{
  split($1, word, " ")
  print toupper(word[1]), $2 * $3
}' year.csv > year2.txt
cmp year1.txt year2.txt && echo "same result"
```

```output

real	0m…s
user	0m…s
sys	0m…s

real	0m…s
user	0m…s
sys	0m…s
same result
```

With the step before, that's as good as it gets: from two programs for each line to one for the whole file. Whenever
you see `while read` around a file and only text is changed in it, ask whether `awk`, `sed`, `cut` or `sort` could take
all of it. The loop is right when something has to be **done** for each line, such as copying a file or asking a
server.

The same goes for `find`. `-exec gzip {} \;` starts `gzip` for every file, `-exec gzip {} +` once for many.

## Search once, not once per word

Which products are on the list? A loop reads the whole file again for every word:

```run
time while read -r id; do
  grep "^$id," products.csv
done < wanted.txt > found1.txt
```

```output

real	0m…s
user	0m…s
sys	0m…s
```

`awk` can remember the list first, and then go through the products once:

```run
time awk -F , '
  NR == FNR { wanted[$1]; next }
  $1 in wanted
' wanted.txt products.csv > found2.txt
cmp found1.txt found2.txt && echo "same result"
```

```output

real	0m…s
user	0m…s
sys	0m…s
same result
```

`NR == FNR` is only true while the first file is read. Mentioning `wanted[$1]` is enough to create an entry, and the
second rule prints the lines of the second file whose first field is among them. They come in the order of the
products; here the list happens to have the same one.

If it doesn't matter where in the line the word is, `grep` can take the list itself:
`grep -wFf wanted.txt products.csv`. In the same way, one `grep -E 'ERROR|WARN|FATAL'` replaces three of them.

## Don't do it at all

**Not more than needed.** Throw lines away first, then sort: `grep ERROR app.log | sort`, not the other way round.
`grep -m 1` stops at the first match. `find` with `-maxdepth` or `-prune` leaves out whole folders. On most systems,
`LC_ALL=C sort` takes a fraction of the time with large files, because it only compares bytes. Then all capital letters
come before the small ones.

**Not in every round.** A value that is always the same belongs in front of the loop: today's date, the name of the
machine, the contents of a settings file.

**Not again.** If the input hasn't changed since the last time, the result is still right. `-ot` means "older than":

```run
cat > report.sh <<'END'
#!/usr/bin/env bash
set -euo pipefail
if [[ year2.txt -ot total.txt ]]; then echo "still up to date"; exit; fi
awk '{ sum += $2 } END { print sum }' year2.txt > total.new
mv total.new total.txt
echo "calculated: $(< total.txt)"
END
bash report.sh
bash report.sh
```

```output
calculated: 136150
still up to date
```

The result gets its real name only when it's complete. If `awk` wrote to `total.txt` directly and was interrupted, half
a result would be "up to date" from then on.

## Waiting? Do it side by side

If the script mostly waits, faster lines don't help. Four checks of two seconds each take eight seconds in a row,
and two when they run at the same time:

```run
SECONDS=0
printf '%s\n' bergen malmo oslo turku |
  xargs -P 4 -I{} bash check-shop.sh {} | sort
(( SECONDS < 8 )) && echo "less than 8 seconds"
```

```output
bergen: fine
malmo: fine
oslo: fine
turku: fine
less than 8 seconds
```

`-P 4` keeps four running. If the processor is the limit, more than `nproc` prints makes no sense.
[Do several things at once](/guides/parallel/) covers failures and mixed output.

## What isn't worth it

- **One program more, outside of loops.** `cat file | grep x` starts one program too many, once. That's a
  thousandth of a second. Change it if it reads better, not for the speed.
- **`[ ]` or `[[ ]]`, `echo` or `printf`.** All of them are built in. You'd need a million rounds to notice.
- **A script that runs at night** and takes three minutes. Nobody is waiting for it.
- **A line that nobody understands any more.** The next change costs more time than it ever saves.
- **Tricks when Bash is the wrong tool.** If a loop has to calculate a lot, or remember a lot, a small program in
  [another language](/guides/bash-or-python/) is faster than the best Bash.

So: measure, change the one slow place, compare the result, measure again. And stop when it's fast enough.
