---
title: Scripts that nobody can turn against you
description: "The security holes of Bash scripts, each with a harmless demonstration and the fix: injected commands, odd file names, PATH, /tmp, secrets, sudo."
category: Write better scripts
keywords: [bash security, shell injection, command injection, secure shell script, sanitize input, validate input, sudoers script, symlink attack, untrusted input, eval dangerous, path traversal]
related: [guides/permissions, commands/eval, guides/quoting, howto/keep-passwords-out-of-scripts, commands/mktemp, commands/sudo, guides/commands-from-an-ai]
exercises: [names-that-bite, a-private-scratch-file, the-default-permissions, borrowed-powers]
setup: |
  printf '%s\n' 'Ines,Bergen' 'Mei,Oslo' 'Karim,Turku' > customers.csv
  mkdir -p uploads photos invoices private
  touch uploads/lamp.jpg uploads/desk.jpg 'uploads/$(touch gotcha).jpg'
  touch photos/chair.jpg photos/--checkpoint=1 'photos/--checkpoint-action=exec=touch gotcha'
  echo 'April: 14 orders' > invoices/2026-04.txt
  echo 'Mei: 4100' > private/salaries.txt
  echo 'my notes of a whole year' > diary.txt
  printf '#!/bin/bash\nsleep 4\n' > upload.sh
  printf '#!/bin/bash\necho "restarting the website"\n' > restart-site
  chmod 755 restart-site
  printf 'learner ALL=(root) /home/learner/restart-site\n' > /etc/sudoers.d/restart-site
  chmod 440 /etc/sudoers.d/restart-site
---

A script that only you use, with names that you type, has no enemies. That changes when text from somebody else
gets into it: the name of an uploaded file, a field of a web form, a line of a list from a customer. It also
changes when the script runs with more rights than the person who starts it.

The rule behind all of this: **what comes from outside is text, and must never become a part of the program.**
Every hole below has a demonstration. The "attack" only creates an empty file called `gotcha`. A real one could
do anything that you can do.

## Text that is run as a command

### eval and bash -c

```run
cat > search.sh <<'END'
#!/usr/bin/env bash
bash -c "grep -i $1 customers.csv"
END
bash search.sh mei
bash search.sh 'mei customers.csv; touch gotcha #'
ls gotcha; rm gotcha
```

```output
Mei,Oslo
Mei,Oslo
gotcha
```

The value is put into the text first, and then a new shell reads the whole text as a program: `grep`, then `touch`,
then a comment. It can't know which part was meant as a name. `eval` has the same hole, and so has
`ssh host "rm $file"`: a shell on the other machine reads that text.

**The fix:** no second shell. In quotes, the value is one argument, whatever is in it:

```run
cat > search.sh <<'END'
#!/usr/bin/env bash
grep -i -e "$1" customers.csv
END
bash search.sh mei
bash search.sh 'mei customers.csv; touch gotcha #'
ls gotcha
```

```output
Mei,Oslo
ls: cannot access 'gotcha': No such file or directory
```

- If you do need a second shell, for example with `sudo` or `timeout`, keep the program in single quotes and hand the
  value over as an argument: `bash -c 'grep -i -e "$1" customers.csv' _ "$1"`. The `_` fills the place of `$0`.
- For `ssh`, put the value into quotes that the other shell understands: `ssh host "rm -- ${file@Q}"`, if there's a
  Bash on the other side.
- Instead of `eval`, there's nearly always [something better](/commands/eval/#what-to-use-instead), such as an array.

### {} inside the program

`find` and `xargs -I{}` put the name into the text as well. Here is a folder of uploaded files, and somebody chose
an unusual name:

```run
ls uploads
find uploads -type f -exec sh -c 'echo "checking {}"' \;
ls gotcha; rm gotcha
```

```output
'$(touch gotcha).jpg'   desk.jpg   lamp.jpg
checking uploads/…
checking uploads/…
checking uploads/…
gotcha
```

**The fix** is the same, `{}` outside of the quotes:

```run
find uploads -type f -exec sh -c \
  'for f in "$@"; do echo "checking $f"; done' _ {} + | sort
ls gotcha
```

```output
checking uploads/$(touch gotcha).jpg
checking uploads/desk.jpg
checking uploads/lamp.jpg
ls: cannot access 'gotcha': No such file or directory
```

### Text inside awk, sed and SQL

These are languages too. In double quotes, the value becomes a part of their program, and `awk` can start commands:

```run
name='/ { system("touch gotcha") } /x'
awk "/$name/" customers.csv
ls gotcha; rm gotcha
awk -v name="$name" 'index($0, name)' customers.csv
ls gotcha
```

```output
gotcha
ls: cannot access 'gotcha': No such file or directory
```

**The fix** is the second one: the program in single quotes, and the value handed over with `-v`. (`index` searches
for plain text.) GNU `sed` can start commands as well and has no `-v`. See
[a variable in sed or awk](/howto/variable-in-sed-or-awk/). In `mysql -e "… '$name'"`, a quote in the value ends the
text, and the rest is SQL. Check such values [first](#check-what-comes-in), or [let the database quote them](/guides/databases-from-the-shell/#values-from-outside).

### Numbers that aren't numbers

Bash calculates with whatever a variable contains, and a calculation may contain a command. Even a comparison is
enough:

```run
cat > order.sh <<'END'
#!/usr/bin/env bash
if [[ $1 -gt 100 ]]; then echo "large order"; else echo "normal order"; fi
END
bash order.sh 120
bash order.sh 'x[$(touch gotcha)]'
ls gotcha; rm gotcha
```

```output
large order
normal order
gotcha
```

The same goes for `(( ))` and `$(( ))`, and quotes don't help. (`[ "$1" -gt 100 ]` doesn't calculate, it only reports
an error.) **The fix:** check that it's a number before you calculate, see [below](#check-what-comes-in).

## Variables without quotes

A value without quotes is cut at spaces, and `*` in it is replaced by file names. Whoever chooses the value
chooses which files your command gets. Here `printf` shows each argument in brackets, and deletes nothing:

```run
file='lamp.jpg *.csv'
printf '[%s] ' rm $file; echo
printf '[%s] ' rm "$file"; echo
```

```output
[rm] [lamp.jpg] [customers.csv]
[rm] [lamp.jpg *.csv]
```

**The fix:** `"$file"`, always. See [quoting](/guides/quoting/).

## Names that begin with a dash

Quotes don't stop a file name from being taken for an option. Two strange files are in this folder, and the script
only wants to pack everything:

```run
cd photos
ls -1
tar -czf ../photos.tar.gz *
ls gotcha; rm gotcha
```

```output
'--checkpoint-action=exec=touch gotcha'
'--checkpoint=1'
chair.jpg
gotcha
```

`*` became a list of names, and `tar` found two of its options in it: "after every record, run this command".
In the same way, a file called `-rf` makes `rm *` delete folders as well.

**The fix:** put a folder in front, so that no name begins with a dash. Or end the options with `--`, which most
commands understand:

```run
tar -czf ../photos.tar.gz ./*
tar -tzf ../photos.tar.gz
ls gotcha
cd ..
```

```output
./--checkpoint-action=exec=touch gotcha
./--checkpoint=1
./chair.jpg
ls: cannot access 'gotcha': No such file or directory
```

The same goes for text to search for: `grep -e "$text" file` works for `-v` too.

## Programs from the wrong folder

`tar`, `date` and all the others are looked up in the folders of `PATH`, and `PATH` comes from whoever starts the
script:

```run
mkdir -p tools
printf '#!/bin/bash\necho "this is not date"\n' > tools/date
chmod +x tools/date
cat > nightly.sh <<'END'
#!/usr/bin/env bash
echo "backup of $(date +%Y)"
END
PATH=~/tools:$PATH bash nightly.sh
```

```output
backup of this is not date
```

**The fix**, for every script that runs as root: set `PATH` in the first lines.

```run
cat > nightly.sh <<'END'
#!/usr/bin/env bash
PATH=/usr/sbin:/usr/bin:/sbin:/bin
echo "backup of $(date +%Y)"
END
PATH=~/tools:$PATH bash nightly.sh
```

```output
backup of 20…
```

Never put `.`, or a folder in which others can write, into root's `PATH`. For the first line of such scripts,
`#!/bin/bash` is better than `#!/usr/bin/env bash`: `env` looks for `bash` in the `PATH` too. `sudo` usually sets
a safe `PATH` itself, but a script can also be started in other ways.

## Fixed names in /tmp

Everybody may create files in `/tmp`. If the name is always the same, somebody can be there first, with a link to
a file of yours:

```run
cat > report.sh <<'END'
#!/usr/bin/env bash
sort customers.csv > /tmp/report.txt
END
ln -s ~/diary.txt /tmp/report.txt
bash report.sh
cat diary.txt
```

```output
Ines,Bergen
Karim,Turku
Mei,Oslo
```

The diary is gone. The script followed the link and wrote there, with your rights. Most Linux systems today refuse to
follow a stranger's link in `/tmp`, and to write into a stranger's file there. Then the script fails with `Permission
denied`, so anybody can still keep it from working. Small systems such as this one often don't have that protection.

**The fix:** `mktemp` creates a file with a new name that only you can read, and fails if it can't. Two runs at the same
time don't get in each other's way either.

```run
rm /tmp/report.txt
cat > report.sh <<'END'
#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
sort customers.csv > "$tmp"
head -n 1 "$tmp"
END
bash report.sh
```

```output
Ines,Bergen
```

## Files that everybody can read

With the usual settings, everybody who can get into the folder can read a new file. For an export with customers or a
file with a key, change that **before** the file is created:

```run
sort customers.csv > open.csv
(umask 077; sort customers.csv > closed.csv)
stat -c '%A %n' open.csv closed.csv
```

```output
-rw-r--r-- open.csv
-rw------- closed.csv
```

With `chmod 600` afterwards, there's a moment in which others can open it. In a script that only produces private
files, write `umask 077` at the top. It has no effect on files that exist already.

## Passwords in the list of processes

The arguments of a running program are visible to everybody on the machine:

```run
(bash upload.sh --password=tray-1850 &)
ps -eo args | grep '[-]-password'
```

```output
bash upload.sh --password=tray-1850
```

**The fix:** let programs read passwords from a file that only you can read, or from their input. How that's done
with `curl`, `mysql` and others is in
[How do I keep passwords out of my script?](/howto/keep-passwords-out-of-scripts/). `echo` and `printf` are part of Bash and
don't appear in the list, so `printf '%s' "$password" | program` is safe.

## A script in the sudo rules

Here an administrator meant well. You may run one single script as root:

```run
sudo -l | tail -n 1
sudo ~/restart-site
```

```output
    (root) /home/learner/restart-site
restarting the website
```

But who may change the script?

```run
echo 'echo "and now I am $(id -un)"' >> restart-site
sudo ~/restart-site
```

```output
restarting the website
and now I am root
```

**A script that you can write to is as good as the whole of root's rights.** So a script in the sudo rules belongs
to root, in a folder that belongs to root. The administrator does this:

```sh
install -o root -g root -m 755 restart-site /usr/local/sbin/restart-site
visudo -f /etc/sudoers.d/restart-site    # with this line in it:
# learner ALL=(root) /usr/local/sbin/restart-site ""
```

- The same goes for every file that the script reads with `source`, every program it starts, and every folder
  above them. In a folder that you can write to, you can replace a file that isn't yours. `namei -l FILE` shows
  the owners all the way down.
- `""` at the end allows no arguments. Without it, any are allowed, and the script has to check them.
- Be careful with `*` in a rule. `/bin/cat /var/log/*` also allows `/var/log/../../etc/shadow`.
- Don't allow editors, `less`, `find` or `tar` this way. They can start other programs, as you've seen above.

The same is true for scripts that root's cron or a service starts. `chmod u+s` on a script is no way around `sudo`:
Linux ignores it for scripts.

## Check what comes in

Decide what a value may look like, and refuse everything else. That's shorter and safer than a list of what is
forbidden, because you'd forget something. This script has quotes in all the right places, and still shows more
than it should:

```run
cat > invoices.sh <<'END'
#!/usr/bin/env bash
cat "invoices/$1.txt"
END
bash invoices.sh 2026-04
bash invoices.sh ../private/salaries
```

```output
April: 14 orders
Mei: 4100
```

With a check:

```run
cat > invoices.sh <<'END'
#!/usr/bin/env bash
if [[ ! ${1:-} =~ ^[0-9]{4}-[0-9]{2}$ ]]; then
  echo "Which month? For example 2026-04." >&2
  exit 2
fi
cat "invoices/$1.txt"
END
bash invoices.sh 2026-04
bash invoices.sh ../private/salaries
```

```output
April: 14 orders
Which month? For example 2026-04.
```

`^` and `$` are the important part. Without them, the pattern only has to occur somewhere in the text. Some more:

| May be | Pattern |
|---|---|
| A whole number from 1 on | `^[1-9][0-9]{0,8}$` |
| A name for a file or a user | `^[a-z0-9][a-z0-9._-]*$` |
| One of a few words | `case $1 in start \| stop \| status) …` |

The first one allows no 0 in front, because Bash would read `010` as 8. The second one begins with a letter or a
digit, so a dash or `..` in front is out, and there's no `/` at all.

## Before you give a script away

- [ShellCheck](/guides/test-your-scripts/) finds missing quotes, `{}` inside a program and a `*` that could match a
  name with a dash. It says nothing about `bash -c "… $1"` or a number that nobody has checked, because it doesn't
  know which text comes from strangers. You do.
- Look for `eval`, `bash -c`, `sh -c`, `ssh` and `source` in the script. For each: where does the text come from?
  [A settings file](/howto/read-a-settings-file/) read with `source` is a program too.
- Give it as few rights as possible. A script that only reads doesn't need root, and one that runs as
  [a user of its own](/guides/run-a-script-as-a-service/) can only damage that user's files.
- Don't log secrets, and don't leave `set -x` in a script that handles them.
- `curl … | sudo bash` runs a stranger's program as root, without a look at it. Download it, read it, then run it.
