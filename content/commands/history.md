---
title: history
description: Lists the commands you typed before, so you can find and repeat them.
category: Shell built-ins
keywords: [clear history, previous command, last command, repeat a command, search old commands, Ctrl+R, bash_history, "!!", history expansion, history with time, HISTTIMEFORMAT]
usage: history [NUM]
options:
  - flags: ["-c"]
    text: Clear the list of this shell. The history file keeps its lines until you also use -w.
  - flags: ["-d"]
    arg: NUM
    text: Delete the command with this number from the list.
  - flags: ["-a"]
    text: Add this shell's new commands to the history file now, not only when it closes.
  - flags: ["-n"]
    text: Read what other shells have added to the history file since.
  - flags: ["-r"]
    text: Read the whole history file and add it to the list.
  - flags: ["-w"]
    text: Replace the history file with the list of this shell.
related: [guides/keyboard-shortcuts, errors/event-not-found, guides/startup-files, commands/clear]
exercises: [that-command-again]
setup: |
  printf 'desk 140\nlamp 25\n' > prices.txt
---

## Look back

```run
grep lamp prices.txt
wc -l prices.txt
history 3
```

```output
lamp 25
2 prices.txt
    1  grep lamp prices.txt
    2  wc -l prices.txt
    3  history 3
```

`history` alone prints the whole list. Search it like any other text:

```run
history | grep lamp
```

```output
    1  grep lamp prices.txt
    4  history | grep lamp
```

## Repeat a command with the keyboard

| Keys | What happens |
|---|---|
| Up, Down | go through earlier commands |
| Ctrl+R, then some letters | find the latest command with these letters in it |
| Ctrl+R again | the next older one |
| Enter | run what is shown |
| Right arrow or End | put it on the line, to change it first |
| Ctrl+G | leave the search |
| Alt+. | insert the last word of the previous command |

Ctrl+R is the one worth learning. `history | grep` is for when you want to see all matches. The
program [`fzf`](/guides/modern-tools/#choose-from-a-list-fzf) makes Ctrl+R show all of them while you type.

## Repeat with `!`

| Typed | Replaced by |
|---|---|
| `!!` | the previous command |
| `!2` | command number 2 |
| `!grep` | the latest command that starts with `grep` |
| `!$` | the last word of the previous command |

Bash prints the full command and runs it at once:

```run
!wc
```

```output
wc -l prices.txt
2 prices.txt
```

`sudo !!` runs the previous command again with `sudo`. Add `:p` to only print it: `!grep:p` shows what would
run and changes nothing. Do that when you aren't sure what comes back.

## Where it's kept

The list is saved in `~/.bash_history` when the shell closes. So with two terminals open, one doesn't see what
you typed in the other. These settings in `~/.bashrc` are worth having:

```sh
HISTSIZE=10000              # commands to remember in this shell
HISTFILESIZE=20000          # lines to keep in the file
HISTCONTROL=ignoreboth      # skip repeats and lines that start with a space
HISTTIMEFORMAT='%F %T  '    # show when each command was run
shopt -s histappend         # always add to the file, never replace it
```

## Keep a secret out of it

With `HISTCONTROL=ignorespace` or `ignoreboth`, a command that starts with a space isn't remembered. If a
password is already in the list, delete its line by number and write the list to the file:

```run
history -d 1
history -w
```

Then change the password anyway: others may have seen it in `ps` while the command ran.

## Usual mistakes

- **`event not found`** appears when a text in double quotes contains `!` followed by a letter. Use single
  quotes.
- **`history` prints nothing in a script.** Scripts don't keep a history.
- **On a Mac it shows only the last 16 commands.** The shell there is zsh. `history 1` shows all of them.
- **`history -c` doesn't clear the file.** Follow it with `history -w`, which writes the empty list.
