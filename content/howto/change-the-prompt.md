---
title: How do I change the Bash prompt?
description: "Set PS1 to choose what the Bash prompt shows: only the folder, colours, the time, the exit status or the Git branch."
category: Programs and the machine
keywords: [PS1, customise prompt, shorten prompt, prompt colour, show git branch, bash prompt too long, prompt escape codes, PROMPT_COMMAND, terminal title, change window title, starship]
related: [guides/startup-files, howto/print-in-colour, howto/set-a-variable-for-good, syntax/special-variables]
exercises: [a-shorter-name, desk-setup]
---

```run
PS1='\u@\h:\W\$ '
```

The variable `PS1` is the prompt. This one looks as usual but shows only the last part of the folder, not the whole path. Go
to a deep folder and see:

```run
cd /usr/share/man
cd
```

To keep it, add the line to `~/.bashrc`. To get the old prompt back, open a new terminal.

The [prompt builder](/prompt/) writes the line for you: choose the parts and the colours, and see at once how it looks. It also
makes one for zsh.

## What you can put in

| Write | Shows |
|---|---|
| `\w`, `\W` | the current folder: the whole path, only its last part |
| `\u`, `\h` | your user name, the name of the machine |
| `\$` | `$`, or `#` for root |
| `\t`, `\A` | the time with seconds, without |
| `\n` | a new line |
| `$?` | the exit status of the last command |

With `@P`, Bash (4.4 or newer) shows what a prompt would look like, so you can try one first:

```run
try='\u in \w \$ '
echo "${try@P}"
```

```output
learner in ~ $
```

If only long paths bother you, keep `\w` and set `PROMPT_DIRTRIM=2`. Bash then shows the last two folders.

`PROMPT_COMMAND` holds a command that Bash runs before each prompt. `PROMPT_COMMAND='history -a'`, for example, saves every line in the history file at
once, and not only when you close the terminal.

## Colours

```sh
PS1='\[\e[1;32m\]\u@\h\[\e[0m\]:\w\$ '
```

`\e[1;32m` switches to bold green and `\e[0m` back. 31 is red, 33 yellow, 34 blue. Every one of them must be between `\[` and
`\]`, so that Bash doesn't count these characters when it works out where the line ends.

A red prompt on the important server is worth the two minutes: you'll look twice before you delete something there.

## The Git branch

```sh
branch() { git branch --show-current 2> /dev/null; }
PS1='\W $(branch) \$ '
```

In single quotes, `$( )` is stored as it is and runs again for each prompt. In double quotes, it would run once, and the
prompt would always show the branch of that moment.

If you want more than that, such as the state of the files, the version of Node.js or the time that the last command took, there are ready-made
prompts. [Starship](https://starship.rs) works in Bash, zsh and others.

## The title of the window

The title of the window or tab is set with a code as well. Text between `\e]0;` and `\a` goes there and not onto the screen:

```sh
printf '\e]0;%s\a' "Backup is running"
```

If your prompt sets a title itself, yours is gone after the command. On Ubuntu and Debian it does: `echo "$PS1"` begins with `\[\e]0;`. For a title that
stays, put yours into the prompt, at the very end of `~/.bashrc`:

```sh
PS1="$PS1"'\[\e]0;web01: \w\a\]'
```

It has to come after `$PS1`. The last title counts, and Ubuntu's is in `$PS1`.

(The terminal on this site has no title to change.)

## Usual mistakes

- **Long commands write over their own beginning.** There's a colour without `\[` and `\]` around it.
- **`$?` is always 0.** It's in double quotes, or something else runs before it, such as `$(branch)`. Put it first.
- **The prompt isn't there after `sudo -i` or `su`.** Root has a `~/.bashrc` of its own.
- **It has no effect in zsh.** There it's `PROMPT='%1~ %# '`, in `~/.zshrc`.
