---
id: command-vanished
title: All commands are gone
kind: fix
level: Easy
topics: [variables]
check: state
---

## Task

A message from a colleague who shares this account with you:

> Every terminal I open since lunch is useless. `ls`, `cat`, `nano`: whatever I type, it says
> `command not found`. The strange thing is that `orders-today`, the shop's own command, still
> works. I only wanted to make that one easier to call.

The terminal in front of you was opened this morning and still works. To see what your colleague
sees, start a new shell in it with `bash`. `exit` brings you back.

Repair it, so that in **every new terminal**

- all the usual commands work again,
- `orders-today` still works, just by its name,
- the other settings are as before.

## Hint 1

Bash doesn't know where commands are. It looks for them in a list of folders, and that list is in a
variable. Compare the variable in the terminal that works with the one in a new shell. (`echo` is
built into Bash, so it works in both.)

## Hint 2

The variable is `PATH`, and new terminals set it in `~/.bashrc`. `grep -n PATH ~/.bashrc` shows the
line. It should add a folder to the list, not replace the list. Then try it with a new `bash`.

## Explanation

"Command not found" for one command usually means a typing mistake. For all of them, it means that
Bash looks in the wrong places. The places are in `PATH`:

```sh
echo "$PATH"                # here: /usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:…
bash -ic 'echo "$PATH"'     # in a new shell: only /home/learner/tools
```

So something that runs when a terminal opens changes the variable. For Bash that is `~/.bashrc`, and
there it is:

```sh
export PATH="$HOME/tools"
```

This is an ordinary assignment, so the old value is gone. The repair puts it back in front:

```sh
export PATH="$PATH:$HOME/tools"
```

`$PATH` is replaced by the list so far, and the new folder is added after a colon.
`"$HOME/tools:$PATH"` works too. The order decides who wins when two folders have a command of the
same name: the first one does. At the end, your folder can't hide a system command by accident.

Usual mistakes:

- **Typing `export PATH=…` in the terminal.** That repairs one terminal, and the next one is broken
  again. It is a good first step when no command works, though.
- **Deleting the line.** The usual commands are back, but `orders-today` is gone.
- **Writing the folders out by hand.** It works until one is missing: here `ls` is in `/bin` and
  `nano` in `/usr/bin`.

Even without `PATH` you're not stuck. Commands built into Bash, such as `echo` and `cd`, always work,
and so does a full path: `/bin/ls`, `/usr/bin/nano ~/.bashrc`.
