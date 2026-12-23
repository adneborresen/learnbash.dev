---
title: Bash cheat sheet
description: The essentials of Bash and the most common Linux commands on one page, in tables, to look up or to print.
category: Start here
keywords: [bash cheatsheet, quick reference, linux commands list, bash syntax overview, summary, pdf, printable]
related: [guides/symbols, guides/keyboard-shortcuts, guides/script-template, guides/one-liners, guides/pitfalls]
exercises: [desk-ready, incident-handover, release-check]
setup: |
  printf 'desk lamp,30\nbookend,12\n' > prices.csv
---

One page to keep next to you. Print it with the print command of your browser. The
[reference](/reference/) has a page with examples for nearly everything here, and [what the symbols mean](/guides/symbols/) lists every
`$`, `&` and bracket.

## Move around and look

| Command | Does |
|---|---|
| `pwd` | Print the current folder |
| `cd DIR`, `cd ..`, `cd`, `cd -` | Go to a folder, up, home, back |
| `ls -la`, `ls -lt`, `ls -lh` | List all with details, newest first, readable sizes |
| `tree -L 2` | Show folders as a tree, two levels deep |
| `cat FILE`, `less FILE` | Print a file, page through it (`q` leaves) |
| `head -n 5 FILE`, `tail -n 5 FILE` | Print the first, the last five lines |
| `tail -f FILE` | Follow a growing file |
| `man CMD`, `CMD --help`, `help CMD` | Manual, summary, help for built-ins |

## Files and folders

| Command | Does |
|---|---|
| `mkdir -p A/B` | Make folders, with the ones above them |
| `touch FILE` | Make an empty file, or set its date to now |
| `cp A B`, `cp -r DIR B`, `cp -a DIR B` | Copy a file, a folder, a folder with dates and permissions |
| `mv A B` | Move or rename |
| `rm FILE`, `rm -r DIR`, `rm -i *.log` | Delete for good; `-i` asks first |
| `ln -s TARGET LINK` | Make a symbolic link |
| `find . -name '*.log' -mtime -7` | Find by name, changed in the last 7 days |
| `du -sh DIR`, `df -h` | Size of a folder, free space on the disks |
| `tar -czf A.tar.gz DIR`, `tar -xzf A.tar.gz` | Pack, unpack |
| `rsync -a DIR/ HOST:DIR/` | Copy what changed, also to another machine |

## Text

| Command | Does |
|---|---|
| `grep -in WORD FILE`, `grep -r WORD DIR` | Find lines, with numbers in any case; in a whole folder |
| `grep -v WORD`, `grep -c WORD` | Lines without it; how many lines have it |
| `sort`, `sort -n`, `sort -t, -k2,2n` | Sort as text, as numbers, by the second field |
| `uniq -c` | Count neighbouring repeats (sort first) |
| `cut -d, -f1,3` | Keep fields 1 and 3, separated by commas |
| `tr a-z A-Z`, `tr -d '\r'` | Exchange characters, delete them |
| `sed 's/old/new/g' FILE`, `sed -n '5,9p'` | Replace text, print lines 5 to 9 |
| `awk -F, '{ s += $2 } END { print s }'` | Add up the second field |
| `wc -l` | Count lines |
| `diff -u OLD NEW` | Show what changed |
| `jq -r '.name' FILE` | Take a value out of JSON |
| `A \| xargs CMD` | Give the words that A prints to CMD as arguments |

## Input and output

| Written | Does |
|---|---|
| `CMD > FILE`, `CMD >> FILE` | Save the output, replacing or adding to the file |
| `CMD 2> FILE` | Save the error messages |
| `CMD > FILE 2>&1` | Save both |
| `CMD > /dev/null 2>&1` | Throw both away |
| `CMD < FILE` | Read input from a file |
| `A \| B` | Give the output of A to B |
| `A \| tee FILE` | Show and save |
| `CMD <<< "text"` | Give it one line as input |
| `CMD <<'END'` … `END` | Give it several lines as input |
| `diff <(A) <(B)` | Use output where a file is expected |

## Variables and expansion

| Written | Is |
|---|---|
| `name=value` | Set. No spaces around `=` |
| `"$name"`, `"${name}s"` | Its value. Keep the quotes |
| `export NAME=value` | Set, also for programs started from here |
| `$(CMD)` | The output of a command |
| `$(( a * 2 + 1 ))` | The result of a calculation, whole numbers only |
| `{a,b}.txt`, `{01..12}` | `a.txt b.txt`, `01 02 … 12` |
| `*`, `?`, `[abc]` | File names: anything, one character, one of these |
| `'…'`, `"…"`, `\` | All literal; `$` still works; the next character literal |

With `f=/srv/shop/photo.old.jpg`:

| Written | Is | Written | Is |
|---|---|---|---|
| `${f##*/}` | `photo.old.jpg` | `${f%/*}` | `/srv/shop` |
| `${f%.*}` | `/srv/shop/photo.old` | `${f##*.}` | `jpg` |
| `${f/old/new}` | first `old` replaced | `${f//o/0}` | every `o` replaced |
| `${#f}` | `23`, the length | `${f:5:4}` | `shop` |
| `${f^^}`, `${f,,}` | upper, lower case | `${v:-x}` | `x` if `v` is empty or not set |

| Special | Is |
|---|---|
| `$1`, `$2` … `${10}` | The arguments of a script or function |
| `"$@"`, `$#` | All arguments, how many |
| `$?` | The exit status of the last command: 0 is success |
| `$$`, `$!` | Process number of the shell, of the last background job |

## Lists

| Written | Does |
|---|---|
| `a=(red blue)`, `a+=(green)` | Make an array, add to it |
| `"${a[0]}"`, `"${a[@]}"`, `${#a[@]}` | First item, all items, how many |
| `mapfile -t a < FILE` | Read lines into an array |
| `declare -A m; m[lamp]=30` | Look up by name |

## Decisions

| Written | Does |
|---|---|
| `if CMD; then …; elif …; else …; fi` | Run something if a command succeeds |
| `A && B`, `A \|\| B` | B only if A succeeded; only if it failed |
| `case $x in a\|b) … ;; *) … ;; esac` | Choose by pattern |

| Test | True if |
|---|---|
| `[[ -e F ]]`, `-f`, `-d` | F exists, is a file, is a folder |
| `[[ -s F ]]`, `-r`, `-w`, `-x` | F isn't empty, can be read, written, run |
| `[[ -z $x ]]`, `[[ -n $x ]]` | Text is empty, isn't empty |
| `[[ $a == b* ]]`, `[[ $a =~ ^[0-9]+$ ]]` | Text matches a pattern, a regular expression |
| `(( a >= 10 ))` | Numbers compare |
| `[[ ! … ]]`, `&&`, `\|\|` | Not, and, or |

## Loops and functions

| Written | Does |
|---|---|
| `for f in *.txt; do …; done` | Once for each file |
| `for (( i = 1; i <= 5; i++ )); do …; done` | Count |
| `while CMD; do …; done` | As long as a command succeeds |
| `while IFS= read -r line; do …; done < FILE` | Once for each line |
| `continue`, `break` | Next round, leave the loop |
| `greet() { local who=$1; echo "Hi, $who"; }` | A function. Call it with `greet Ada` |

## Processes

| Command | Does |
|---|---|
| `ps aux`, `pgrep -a NAME` | All processes, those with this name |
| `top` | Watch the busiest (`q` leaves) |
| `kill PID`, `kill -KILL PID` | Ask to stop, force to stop |
| `CMD &`, `jobs`, `fg`, `bg`, `wait` | Background, list, forward, resume, wait for all |
| Ctrl+C, Ctrl+Z, Ctrl+D | Stop, pause, end of input |
| `timeout 10 CMD` | Give it ten seconds |

## Permissions

| Written | Is |
|---|---|
| `chmod u+x FILE` | Let the owner run it |
| `chmod 644 FILE`, `600`, `755` | `rw-r--r--`, `rw-------`, `rwxr-xr-x` |
| `sudo chown USER:GROUP FILE` | Change owner and group |
| `sudo CMD` | Run one command as administrator |

## Server and network

| Command | Does |
|---|---|
| `ssh USER@HOST`, `scp FILE HOST:` | Log in, copy a file there |
| `curl -I URL`, `curl -O URL` | Show the answer's headers, download |
| `ss -ltnp` | Which programs listen on which port |
| `ip addr`, `dig NAME` | Own addresses, ask the DNS |
| `systemctl status NAME` | Is the service running? |
| `journalctl -u NAME -e` | The end of its log |
| `free -h`, `uptime` | Memory, load |
| `whoami`, `hostname`, `date +%F` | Who, where, and today as `2026-03-05` |

## In a script

| Written | Does |
|---|---|
| `#!/usr/bin/env bash` | The first line: run this file with Bash |
| `chmod +x FILE`, `./FILE` | Make it a program, start it |
| `set -euo pipefail` | Stop at errors, at names that aren't set, at failures in a pipe |
| `bash -n FILE`, `bash -x FILE` | Check the syntax, show each command as it runs |
| `read -rp 'Name? ' name` | Ask the person at the keyboard |
| `echo "…" >&2`, `exit 1` | Print an error message, end with a failure |
| `trap 'rm -f "$tmp"' EXIT` | Clean up, however the script ends |

## A script to start from

```run
cat > total.sh <<'END'
#!/usr/bin/env bash
set -euo pipefail

file=${1:?usage: total.sh FILE}
sum=0
while IFS=, read -r name price; do
  echo "$name costs $price"
  sum=$(( sum + price ))
done < "$file"
echo "Total: $sum"
END
bash total.sh prices.csv
```

```output
desk lamp costs 30
bookend costs 12
Total: 42
```

The [script template](/guides/script-template/) explains each line of a fuller version.
