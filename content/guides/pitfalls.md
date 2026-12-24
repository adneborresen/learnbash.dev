---
title: 20 Bash pitfalls
description: "The mistakes people really make in Bash, each with what happens and how to write it correctly: quotes, tests, loops, files, numbers."
category: Write better scripts
keywords: [common bash mistakes, bash gotchas, why doesn't my script work, bugs, best practices, unary operator expected, variable lost in loop]
related: [guides/quoting, guides/strict-mode, guides/debug-a-script, guides/safe-loops-over-files, guides/test-your-scripts, guides/commands-from-an-ai]
exercises: [keep-it-together, it-carried-on, a-name-that-isnt-set, compare-numbers]
setup: |
  mkdir -p docs
  touch 'docs/price list.txt' docs/notes.txt
  printf 'pear\napple\nfig\n' > fruit.txt
---

Nearly everybody has made each of these at least once. Each one shows what people write, what
happens, and what to write instead.

## Words and quotes

### 1. Spaces around `=`

```run
city = Bergen
```

```output
-bash: city: command not found
```

Bash takes the first word as a command. **Right:** `city=Bergen`.

### 2. A variable without quotes

```run
file='docs/price list.txt'
ls $file
```

```output
ls: cannot access 'docs/price': No such file or directory
ls: cannot access 'list.txt': No such file or directory
```

The value is cut at the space. **Right:** `ls "$file"`. Quote every variable, also when you think
there's no space in it.

### 3. A tilde in quotes

```run
ls "~/docs"
```

```output
ls: cannot access '~/docs': No such file or directory
```

`~` means your home folder only without quotes. **Right:** `ls ~/docs` or `ls "$HOME/docs"`.

### 4. A command with its options in a variable

```run
show='ls "docs/price list.txt"'
$show
```

```output
ls: cannot access '"docs/price': No such file or directory
ls: cannot access 'list.txt"': No such file or directory
```

Quotes in a value are ordinary characters. **Right:** an array, `show=(ls "docs/price list.txt")`
and `"${show[@]}"`, or a function.

## Tests

### 5. `[` with an empty variable

```run
answer=
[ $answer = yes ] && echo "go on"
```

```output
-bash: [: =: unary operator expected
```

Without quotes, the empty value disappears and `[` sees `= yes`. **Right:** `[[ $answer == yes ]]`,
or `[ "$answer" = yes ]`.

### 6. Comparing numbers as text

```run
[[ 9 > 10 ]] && echo "9 is more than 10"
```

```output
9 is more than 10
```

`>` in `[[ ]]` compares text, and `9` comes after `1`. In `[ 9 > 10 ]` it's worse: that creates a
file called `10`. **Right:** `(( 9 > 10 ))` or `[ 9 -gt 10 ]`.

### 7. A command inside `[ ]`

```run
if [ grep -q fig fruit.txt ]; then echo "there are figs"; fi
```

```output
-bash: [: syntax error: `-q' unexpected
```

`[` is a command itself, not a part of `if`. **Right:** `if grep -q fig fruit.txt; then`. Like any
command it needs spaces around it: `[$n = 5]` looks for a command called `[3` if `n` is 3.

### 8. `A && B || C` as if and else

```run
true && ls docs/orders.txt || echo "that wasn't true"
```

```output
ls: cannot access 'docs/orders.txt': No such file or directory
that wasn't true
```

C also runs when A succeeded and **B** failed. **Right:** `if A; then B; else C; fi`.

## Loops

### 9. Looping over the output of `ls`

```run
for f in $(ls docs); do echo "[$f]"; done
```

```output
[notes.txt]
[price]
[list.txt]
```

**Right:** `for f in docs/*; do`. A wildcard keeps every name whole.

### 10. A wildcard that matches nothing

```run
for f in docs/*.pdf; do echo "converting $f"; done
```

```output
converting docs/*.pdf
```

The pattern stays as it is when no file fits. **Right:** `[[ -e $f ]] || continue` as the first line
of the loop, or `shopt -s nullglob` before it.

### 11. A variable that is lost after the loop

```run
count=0
cat fruit.txt | while read -r line; do count=$(( count + 1 )); done
echo "$count"
```

```output
0
```

Each part of a pipeline runs in its own copy of the shell. **Right:**
`while read -r line; do …; done < fruit.txt`.

### 12. `ssh` in a loop that reads a list

```sh
while read -r host; do ssh "$host" uptime; done < servers.txt
```

Only the first server is visited. `ssh` reads its input too, and swallows the rest of the list.
**Right:** `ssh -n "$host" uptime`. `ffmpeg` needs `-nostdin` for the same reason.

### 13. `{1..$n}`

```run
n=3
for i in {1..$n}; do echo "round $i"; done
```

```output
round {1..3}
```

Braces are expanded before variables. **Right:** `for (( i = 1; i <= n; i++ )); do`.

## Files

### 14. Writing to the file you're reading

```run
sort fruit.txt > fruit.txt
wc -l fruit.txt
```

```output
0 fruit.txt
```

`>` empties the file before `sort` starts. **Right:** `sort -o fruit.txt fruit.txt`, or write to a
new file and rename it.

### 15. `2>&1` in the wrong place

```run
ls nowhere 2>&1 > all.txt
```

```output
ls: cannot access 'nowhere': No such file or directory
```

Redirections work from left to right: the errors went to the screen, and only then the output to the
file. **Right:** `ls nowhere > all.txt 2>&1`.

### 16. `sudo echo … > file`

```run
sudo echo "127.0.0.1 shop.test" > /etc/hosts
```

```output
-bash: /etc/hosts: Permission denied
```

Your own shell opens the file, without the rights of `sudo`. **Right:**
`echo "127.0.0.1 shop.test" | sudo tee -a /etc/hosts`.

### 17. `cd` without a check

```run
bash -c 'cd /srv/old-shop; echo "now rm -rf ./* would clean $PWD"'
```

```output
bash: line 1: cd: /srv/old-shop: No such file or directory
now rm -rf ./* would clean /home/learner
```

**Right:** `cd /srv/old-shop || exit 1`.

### 18. A path that starts with an empty variable

```run
echo rm -rf "$target/cache"
echo rm -rf "${target:?is empty}/cache"
```

```output
rm -rf /cache
-bash: target: is empty
```

(`echo` keeps this harmless.) An empty value turns a folder of yours into one of the system.
**Right:** `"${target:?}/cache"`, which stops when the value is empty, and `set -u` in the script.

## Numbers and results

### 19. A number that starts with 0

```run
month=08
echo $(( month + 1 ))
```

```output
-bash: 08: value too great for base (error token is "08")
```

A leading 0 means octal, where the digits end at 7. **Right:** `$(( 10#$month + 1 ))`.

### 20. `local` hides a failure

```run
load() { local data=$(cat gone.txt) || echo "load failed"; }
load
```

```output
cat: gone.txt: No such file or directory
```

The message `load failed` never comes: the exit status is that of `local`, and that worked. `export`
and `readonly` do the same. **Right:** two lines, `local data` and `data=$(cat gone.txt) || …`.

## A habit that prevents most of them

Quote variables, prefer `[[ ]]` and `(( ))`, begin scripts with `set -euo pipefail`, and put `echo`
in front of anything that deletes until you've seen the list. Then run
[ShellCheck](/guides/test-your-scripts/): in a script, it reports sixteen of these twenty mistakes.
The [style guide](/guides/style-guide/) has the other habits.
