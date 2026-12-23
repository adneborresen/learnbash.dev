---
title: "Strict mode in detail: what set -euo pipefail does and doesn't do"
description: "What set -e, set -u and pipefail do, where they don't stop a script although you'd expect it, and how to handle failures you expect."
category: Write better scripts
keywords: [set -e, errexit, nounset, pipefail, stop script on error, unofficial bash strict mode, exit on error, inherit_errexit, exit when any command fails]
related: [syntax/strict-mode, commands/set, syntax/trap, guides/debug-a-script, syntax/exit-status]
exercises: [it-carried-on, stop-at-the-first-error, a-name-that-isnt-set, failure-in-the-middle, backup-is-empty]
setup: |
  printf '1041,desk lamp\n1042,bookend\n' > orders.csv
---

A Bash script carries on after an error. At the prompt that's what you want. In a script it can do
harm, because the next line relies on the one that failed:

```run
cat > tidy.sh <<'END'
cd /srv/shop/tmp
echo "deleting everything in $PWD"
END
bash tidy.sh
```

```output
tidy.sh: line 1: cd: /srv/shop/tmp: No such file or directory
deleting everything in /home/learner
```

This line at the top of a script changes that:

```sh
set -euo pipefail
```

It's three settings. They're a safety net: useful, and with holes you should know.

## `set -e`: stop when a command fails

A command that ends with an exit status other than 0 ends the script, with the same status.

```run
cat > tidy.sh <<'END'
set -e
cd /srv/shop/tmp
echo "deleting everything in $PWD"
END
bash tidy.sh
```

```output
tidy.sh: line 2: cd: /srv/shop/tmp: No such file or directory
```

## `set -u`: stop at a variable that isn't set

Without it, a misspelt name is an empty value, and `rm -rf "$cache"/*` becomes `rm -rf /*`.

```run
cat > clean.sh <<'END'
set -u
cache=/tmp/shop-cache
echo "rm -rf $cahce/old"
END
bash clean.sh
```

```output
clean.sh: line 3: cahce: unbound variable
```

It only reports names that don't exist. A variable that exists and is empty passes. For a value that
must never be empty, use `${cache:?}`: it stops the script for both.

Optional arguments need a default now: `${1:-}` is `$1`, or empty if there is none.

## `pipefail`: a pipeline fails when any part fails

Normally only the last command of a pipeline counts, so this looks like a success:

```run
sort order.csv | head -n 1; echo "status: $?"
set -o pipefail
sort order.csv | head -n 1; echo "status: $?"
set +o pipefail
```

```output
sort: cannot read: order.csv: No such file or directory
status: 0
sort: cannot read: order.csv: No such file or directory
status: 2
```

Together with `-e`, the script stops there. Without `pipefail`, `mysqldump … | gzip > backup.gz`
happily produces an empty backup.

(Try `-e` and `-u` in scripts, not at your prompt: there, the first typing mistake would close your
terminal.)

## Failures you expect

Not every status above 0 is an error. `grep` returns 1 when nothing matches, `diff` returns 1 when
files differ. With `set -e`, both end the script. Tell Bash that you're looking at the result
yourself:

```run
cat > search.sh <<'END'
set -euo pipefail
if grep -q lamp orders.csv; then
  echo "somebody ordered a lamp"
fi
chairs=$(grep -c chair orders.csv || true)
echo "chairs: $chairs"
status=0
diff orders.csv old.csv 2> /dev/null || status=$?
echo "diff said $status"
END
bash search.sh
```

```output
somebody ordered a lamp
chairs: 0
diff said 2
```

- `if command; then` never stops the script.
- `command || true` ignores the failure. It ignores every failure, so use it for one command, not
  for a long line.
- `command || status=$?` keeps the status, to decide later. Here 1 would mean "different", and 2
  means that a file is missing.

## Where `set -e` doesn't stop

It's off wherever Bash is testing a result: after `if`, `while`, `until` and `!`, and in everything
on the left of `&&` or `||`. That's sensible, but it reaches further than you'd think. **It's also off
inside a function that is called there:**

```run
cat > save.sh <<'END'
set -euo pipefail
save() {
  cp orders.csv /srv/backup/
  echo "saved"
}
if save; then echo "all is well"; fi
END
bash save.sh
```

```output
cp: cannot create regular file '/srv/backup/': Not a directory
saved
all is well
```

`cp` failed, the function went on, and its last command was a successful `echo`. In functions, say
explicitly what must work: `cp orders.csv /srv/backup/ || return 1`.

More holes:

| Written | What happens |
|---|---|
| `local x=$(command)` | The status is that of `local`, which succeeded. Write `local x; x=$(command)` |
| `echo "$(command)"` | The status is that of `echo` |
| `x=$(first; second)` | `-e` is off inside `$( )`, only the status of `second` counts. `shopt -s inherit_errexit` turns it on |
| `diff <(command) file` | Nobody looks at the status of `command` |

## Where it stops and shouldn't

**Counting.** `(( ))` fails when the result is 0:

```run
bash -e -c 'n=0; (( n++ )); echo "counted"'; echo "status: $?"
bash -e -c 'n=0; n=$(( n + 1 )); echo "counted"'
```

```output
status: 1
counted
```

`n++` gives the old value, 0, and that counts as "no". Write `n=$(( n + 1 ))` instead.

**`&&` as the last line of a function.** `[[ -n $debug ]] && echo "$debug"` fails when `debug` is
empty. As the last line, that makes the function fail, and the caller stops. Use `if`.

**A pipeline whose reader leaves early.** `head` stops reading after a few lines. The command before
it then gets a signal, and `pipefail` counts that as a failure:

```run
bash -eo pipefail -c 'seq 100000 | head -n 1; echo done'; echo "status: $?"
```

```output
1
status: 141
```

141 is 128 + 13, the number of the signal SIGPIPE. Write `|| true` after such a line, or let one
command do it: `sed -n 1p` reads to the end.

## Say where it stopped

`set -e` ends the script without a word. A trap on `ERR` prints the place. `-E` makes it work inside
functions too:

```run
cat > report.sh <<'END'
set -Eeuo pipefail
trap 'echo "$0: line $LINENO: failed: $BASH_COMMAND" >&2' ERR
report() {
  wc -l < order.csv
}
report
echo "finished"
END
bash report.sh
```

```output
report.sh: line 4: order.csv: No such file or directory
report.sh: line 4: failed: wc -l < order.csv
```

## Should I use it?

Yes, for scripts that do one thing after another, such as backups and deployments. It catches the
mistake you didn't think of, and it costs one line.

But it doesn't replace thinking about failures. Check what matters yourself, with a message that
helps:

```sh
cd "${dir:?}" || { echo "can't open $dir" >&2; exit 1; }
```

Some experienced people leave out `-e` because of its holes, and check every important command like
this. Both are fine. What doesn't work is to write `set -e` and believe that nothing can go wrong
any more.

One more line you may see is `IFS=$'\n\t'`. It stops Bash from splitting values at spaces. If you
[quote your variables](/guides/quoting/), you don't need it.
