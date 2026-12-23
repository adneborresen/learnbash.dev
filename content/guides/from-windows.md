---
title: "Bash for people who know Windows"
description: "Drives, paths, file endings, hidden files and wildcards work differently on Linux. With a table of 25 commands from cmd and PowerShell to Bash."
category: Start here
keywords: [cmd to bash, powershell to bash, windows commands in linux, dir in linux, ipconfig linux, dos commands, switch from windows to linux, wsl, backslash or slash, "copy command linux", cls]
related: [guides/open-a-terminal, guides/first-ten-commands, guides/linux-folders, howto/windows-line-endings, guides/filenames-with-spaces]
exercises: [back-on-track, names-with-spaces, permission-denied]
setup: |
  mkdir -p shop/orders shop/photos
  printf 'Mon-Fri 9 to 17\n' > shop/Notice.txt
  printf 'Order 1041\n' > shop/orders/1041.txt
  printf 'Order 1042\n' > shop/orders/1042.txt
  printf 'read me first\n' > shop/README
  printf 'mail=ada@shop.test\n' > shop/.settings
  printf '#!/bin/bash\necho "printing 2 labels"\n' > shop/labels
  chmod +x shop/labels
  touch -d '2026-03-02 09:00' shop/README shop/labels
---

If you've used the Command Prompt or PowerShell, you know most of the ideas already: a current folder, commands with
options, pipes. The differences are small, but they're in places where you don't look for them. If you only need the name
of a command, go to [the table](#25-commands).

You need no Linux computer to follow along. Press Run, and a small one starts on this page.

## There's one tree, and no drives

Linux has no `C:`. Everything hangs below `/`, and a second disk or a USB stick appears as a folder somewhere in it.

| Windows | Linux |
|---|---|
| `C:\` | `/` |
| `C:\Users\Ada` | `/home/ada`, or `~` for short |
| `C:\Program Files` | `/usr/bin` for nearly all programs |
| `C:\Windows\Temp`, `%TEMP%` | `/tmp` |
| `D:\`, a USB stick | a folder, often in `/mnt` or `/media` |
| the registry | text files: `/etc` for the system, hidden files in `~` for you |

More in [the folders of Linux](/guides/linux-folders/).

## The slash leans the other way

Paths are written with `/`. The backslash exists too, but it means "take the next character as it is", so it
disappears:

```run
cd shop\orders
cd shop/orders
pwd
```

```output
-bash: cd: shoporders: No such file or directory
/home/learner/shop/orders
```

Because `/` separates folders, options don't begin with it. They begin with a dash: `ls -l`, not `ls /l`. And there has to
be a space after `cd`:

```run
cd..
cd ..
pwd
```

```output
-bash: cd..: command not found
/home/learner/shop
```

## Capital letters count

`Notice.txt` and `notice.txt` are two different files, and can lie next to each other in the same folder:

```run
cat notice.txt
cat Notice.txt
```

```output
cat: notice.txt: No such file or directory
Mon-Fri 9 to 17
```

It's the same with commands and options: `ls -r` and `ls -R` do different things. Let Tab complete the names, then
they're always right. This is also why a website made on Windows can lose its pictures on a Linux server: the page
says `Logo.png`, and the file is called `logo.png`.

## A program needs no `.exe`

On Windows, the ending decides whether a file can be run. On Linux, a permission does. The ending is a part of
the name like any other, and programs have none:

```run
ls -l README labels
./labels
```

```output
-rw-r--r-- 1 learner learner 14 Mar  2  2026 README
-rwxr-xr-x 1 learner learner 37 Mar  2  2026 labels
printing 2 labels
```

The `x` in the first column is the permission to run it. For a script of your own, set it with `chmod +x FILE`. The `./` is
needed because Bash, unlike the Command Prompt, doesn't look for programs in the current folder. PowerShell is as strict
as Bash about that.

## Hidden files begin with a dot

There's no "hidden" property. A name that begins with a dot is left out by `ls`, and `-A` shows it:

```run
ls
ls -A
```

```output
Notice.txt  README  labels  orders  photos
.settings  Notice.txt  README  labels  orders  photos
```

In your home folder these are the settings of your programs. They're ordinary text files, so you can copy them to the
next computer.

## The shell fills in `*`, not the command

On Windows, each command handles `*` itself. In Bash, the shell replaces it by the matching names before the command
starts. Usually you don't notice. In three cases you do:

- **`*.*` isn't "everything".** It means names with a dot in them. Everything is just `*`:

```run
echo *.*
echo *
```

```output
Notice.txt
Notice.txt README labels orders photos
```

- **`ren *.txt *.bak` has no counterpart.** With two files, `mv *.txt *.bak` becomes `mv 1041.txt 1042.txt *.bak`, and
  fails. With only one, you get a file whose name is really `*.bak`. Use a loop, as in
  [How do I rename many files?](/howto/rename-many-files/)
- **`del *.txt` asks nothing, and neither does `rm *.txt`.** Try the pattern with `ls` first: `ls *.txt`.

## Text instead of objects

PowerShell passes objects through a pipe, with properties that have names. Bash passes text, line by line. So where you'd
write `Sort-Object Length`, you either ask the command for the order you want, or cut the column out of the text:

| PowerShell | Bash |
|---|---|
| `Get-ChildItem \| Sort-Object Length` | `ls -lSr` |
| `Get-Process \| Where-Object CPU -gt 100` | `ps aux \| awk '$3 > 50'` (per cent, not seconds) |
| `Get-Content a.log \| Select-String error` | `grep -i error a.log` |
| `Import-Csv a.csv \| Select-Object name` | `cut -d , -f 1 a.csv` |

That's less exact, and it works with every program ever written. [The pipe](/syntax/pipe/) has more.

## 25 commands

| cmd | PowerShell | Bash |
|---|---|---|
| `dir` | `Get-ChildItem` | [`ls -l`](/commands/ls/) |
| `dir /a` | `Get-ChildItem -Force` | `ls -la` |
| `dir /s /b *.log` | `Get-ChildItem -Recurse -Filter *.log` | [`find . -name '*.log'`](/commands/find/) |
| `cd` (alone) | `Get-Location` | [`pwd`](/commands/pwd/) |
| `cd shop` | `Set-Location shop` | [`cd shop`](/commands/cd/) |
| `md shop` | `New-Item shop -ItemType Directory` | [`mkdir shop`](/commands/mkdir/) |
| `copy a b` | `Copy-Item a b` | [`cp a b`](/commands/cp/) |
| `robocopy a b /e` | `Copy-Item a b -Recurse` | `cp -r a b`, [`rsync -a a/ b`](/commands/rsync/) |
| `move a b`, `ren a b` | `Move-Item a b`, `Rename-Item a b` | [`mv a b`](/commands/mv/) |
| `del a` | `Remove-Item a` | [`rm a`](/commands/rm/) |
| `rd /s shop` | `Remove-Item shop -Recurse` | `rm -r shop` |
| `type a` | `Get-Content a` | [`cat a`](/commands/cat/) |
| `more a` | `Get-Content a \| more` | [`less a`](/commands/less/) |
| – | `Get-Content a -Tail 10 -Wait` | [`tail -f a`](/commands/tail/) |
| `findstr /i word a` | `Select-String word a` | [`grep -i word a`](/commands/grep/) |
| `fc a b` | `Compare-Object (gc a) (gc b)` | [`diff a b`](/commands/diff/) |
| `echo %PATH%` | `$env:PATH` | `echo "$PATH"` |
| `set NAME=x` | `$env:NAME = 'x'` | [`export NAME=x`](/commands/export/) |
| `where git` | `Get-Command git` | [`type git`](/commands/type/) |
| `cls` | `Clear-Host` | `clear`, or Ctrl+L |
| `tasklist` | `Get-Process` | [`ps aux`](/commands/ps/) |
| `taskkill /pid 812` | `Stop-Process -Id 812` | [`kill 812`](/commands/kill/) |
| `ipconfig` | `Get-NetIPAddress` | [`ip address`](/commands/ip/) |
| `netstat -ano` | `Get-NetTCPConnection` | [`ss -tnap`](/commands/ss/) |
| `copy /?` | `Get-Help Copy-Item` | `cp --help`, [`man cp`](/commands/man/) |

Some names exist on both sides and mean something else. In PowerShell on Windows, `ls`, `cp`, `rm` and `cat` are short names
for its own commands, so `ls -la` fails there. In Bash, `type` says what a command is, and doesn't print a file.

And for installing programs: instead of a website and `setup.exe`, or `winget install`, Linux has
[package managers](/guides/package-managers/).

## Small things that surprise

- **Copy and paste** in a terminal are Ctrl+Shift+C and Ctrl+Shift+V. Ctrl+C stops the running program, as on Windows.
- **Ctrl+Z** doesn't end the input, it pauses the program. The end of input is Ctrl+D.
- **"Run as administrator"** is [`sudo`](/commands/sudo/), in front of a single command, not a different window.
- **No message means success.** `cp` says nothing at all, not "1 file(s) copied".
- **There's no waste bin.** `rm` deletes for good, as `del` does.
- **Lines end differently.** Scripts that were saved by a Windows editor may fail with `$'\r': command not found`. See
  [Windows line endings](/howto/windows-line-endings/).
- **`nul` is `/dev/null`.** `> nul` creates a file called `nul`.
- **`mkdir a/b`** fails if `a` doesn't exist. `mkdir -p a/b` creates both, as `md a\b` does.
- **`&`** between two commands doesn't run one after the other: it sends the first into the background. Write `;`, or `&&`
  if the second should only run when the first worked.
- **The folders in `PATH`** are separated by `:`, not by `;`.

## Bash on your Windows computer

The Windows Subsystem for Linux (WSL) is a real Linux that runs inside Windows. `wsl --install` in an administrator's
PowerShell sets it up, with Ubuntu. Your Windows files are then under `/mnt/c`, and Linux programs can be started from
PowerShell with `wsl` in front, such as `wsl ls -l`. Keep the files you work on with Linux in your Linux home folder: it's
faster there, and permissions work. [Open a terminal](/guides/open-a-terminal/#windows) has the steps and what to do if it
fails. Git Bash, which comes with Git for Windows, is a smaller choice for a few commands.
A whole Linux [next to Windows](/guides/install-linux/#next-to-windows) is the largest one.

Next: [the first ten commands](/guides/first-ten-commands/), or the [course](/) from the beginning.
