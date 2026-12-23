---
title: What's different in Ubuntu 26.04
description: Ubuntu 26.04 has rewritten versions of sudo, ls, sort and many other commands. They work as before, but their messages look different.
category: Understand the shell
keywords: [uutils, rust coreutils, sudo-rs, "I'm sorry. I'm afraid I can't do that", "[sudo: authenticate] Password:", "unexpected argument found", "the following required arguments were not provided", "ls sorts capital letters first", ubuntu 25.10, stars while typing password, "preserving the entire environment is not supported", "invalid digit found in string"]
related: [commands/sudo, guides/bash-versions, errors/invalid-option, errors/not-in-the-sudoers-file, guides/get-help, howto/upgrade-to-a-new-ubuntu]
---

Commands such as `ls`, `cat`, `sort` and `mkdir` came from the GNU project for more than thirty years. Since version 25.10, Ubuntu uses
new versions of most of them, written in the programming language Rust: the collection is called **uutils**. `sudo` was replaced too,
by **sudo-rs**. The first version with long support that has them is 26.04.

**What you learn here stays right.** We ran the examples of all our pages on Ubuntu 24.04 and on 26.04. The commands and their options
gave the same results. What differs is mostly the wording of messages, and that's confusing when you search for one.

## Which ones do I have?

```run
ls --version | head -n 1
```

```output
ls (GNU coreutils) …
```

This machine has the GNU version. On Ubuntu 26.04 you see `ls (uutils coreutils)` and a number.

Not everything changed. `cp`, `mv`, `rm` and `df` are still the GNU versions in 26.04, and so are `grep`, `sed`, `find`, `xargs` and
`tar`, which belong to other collections. Bash is there in version 5.3, whose messages differ a little too: see
[which version of Bash has what](/guides/bash-versions/).

## sudo

The question for your password looks different, and you see a star for every character you type:

```
[sudo: authenticate] Password: ****
```

Before, nothing appeared at all. The password is still your own, not root's.

| Before | Ubuntu 26.04 |
|---|---|
| `ada is not in the sudoers file.` | `sudo: I'm sorry ada. I'm afraid I can't do that` |
| `Sorry, try again.` | `sudo: Authentication failed, try again.` |
| `sudo: a terminal is required to read the password` | `sudo: A terminal is required to authenticate` |
| `sudo: lss: command not found` | `sudo: 'lss': command not found` |
| `sudo: unknown user shop` | `sudo: user 'shop' not found` |

The first one isn't a joke by somebody who broke into your computer. It's a line from the film *2001*, and it means that
[you aren't allowed to use `sudo`](/errors/not-in-the-sudoers-file/).

`sudo -E`, which passes on all your variables, no longer works:

```
sudo: preserving the entire environment is not supported, '-E' is ignored
```

Name the ones that the command needs: `sudo EDITOR=nano crontab -e`.

## Wrong options and missing names

Many of the new commands start these messages with `error:` and don't say which command it was:

| You typed | Before | Ubuntu 26.04 |
|---|---|---|
| `ls -y` | `ls: invalid option -- 'y'` | `error: unexpected argument '-y' found` |
| `ls --sort-by=size` | `ls: unrecognized option '--sort-by=size'` | `error: unexpected argument '--sort-by' found` |
| `mkdir` | `mkdir: missing operand` | `error: the following required arguments were not provided:` |
| `mkdir photos`, which exists | `mkdir: cannot create directory 'photos': File exists` | `mkdir: photos: File exists` |
| `mkdir a/b` without `a` | `mkdir: cannot create directory 'a/b': No such file or directory` | `mkdir: No such file or directory` |
| `ln -s old new`, and `new` exists | `ln: failed to create symbolic link 'new': File exists` | `ln: failed to create symbolic link 'new': Already exists` |
| `chmod 999 file` | `chmod: invalid mode: '999'` | `chmod: invalid digit found in string` |

Below the first two you find a tip. Sometimes it's just right (`a similar argument exists: '--sort'`). The other one,
`to pass '-y' as a value, use '-- -y'`, is meant for a file whose name begins with a dash. If you mistyped an option, ignore it.

`(os error 1)` or `(os error 2)` at the end of a message is only the number of the error. Search for the words in front of it.

## Another order

`ls` now lists names with a capital letter before all others. Before, it mixed them, as a dictionary does, if `echo $LANG` says
something like `en_US.UTF-8`. On most desktops it does. (With `C.UTF-8`, as on many servers, capitals always came first.)

```
Before:        a  A  b  B
Ubuntu 26.04:  A  B  a  b
```

If you look for `Zoo` at the end of a long list, look further up. `sort` still mixes them. Only
`sort -f` puts letters such as `é` and `ø` in another place than before.

In a script, don't rely on either. `LC_ALL=C sort` gives the same order everywhere.

One more difference in `ls -l`: a `+` after the permissions used to mean that a file has [extra rules](/commands/setfacl/). Now it also
stands behind files with other additional data, such as those that Samba writes. `getfacl FILE` shows whether there are rules.

## In scripts

- **Never compare the text of an error message.** Use the exit status: `if mkdir photos 2> /dev/null; then …`. It's
  the reason why most scripts notice nothing of the change.
- **`stdbuf -oL` has no effect on `cut` and `uniq`.** In `tail -f app.log | stdbuf -oL cut -c1-80 | grep error`, the lines now arrive late,
  many at once. With the old ones it works: `stdbuf -oL gnucut -c1-80`.
- `ls --version | grep GNU`, as a test for "is this Linux and not a Mac?", now fails. `uname -s` answers that question.
- **`who` prints nothing**, even if people are logged in. [`w`](/commands/w/) or `gnuwho` shows them.
- **`ln -sfn` deletes the old link before it makes the new one.** For a moment there is none, which a busy website notices. If you
  switch versions that way, [rename a new link over the old one](/commands/ln/#point-it-somewhere-else) instead.

## Go back to the old ones

You rarely need to. The GNU versions are still installed, with `gnu` in front of their names:

```sh
gnuls -l
gnusort -f names.txt
```

If a script really depends on them, this replaces the new commands on the whole machine:

```sh
sudo apt install coreutils-from-gnu coreutils-from-uutils- --allow-remove-essential
```

The dash after the second name isn't a typing mistake: it removes that package in the same step. For `sudo`, the old program is there
as `sudo.ws`, and this makes it the usual one again:

```sh
sudo update-alternatives --set sudo /usr/bin/sudo.ws
```
