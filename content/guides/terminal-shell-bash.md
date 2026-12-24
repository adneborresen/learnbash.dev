---
title: "Terminal, shell, Bash: what's the difference?"
description: "What terminal, console, shell, Bash, command line and prompt mean, and what happens between your keyboard and the running command."
category: Start here
keywords: [terminal vs shell, console, command line, cli, what is bash, tty, terminal emulator, login shell]
related: [guides/open-a-terminal, guides/bash-sh-zsh, guides/how-bash-reads-a-line, guides/startup-files, guides/glossary, guides/your-first-script]
exercises: [look-around]
---

People use these words as if they were the same. For everyday use that's fine. When something
doesn't work, it helps to know which part is speaking: the window, the shell, or the command.

| Word | What it is | Examples |
|---|---|---|
| Terminal | The window: shows text, passes on your keys | GNOME Terminal, Konsole, iTerm2, Windows Terminal |
| Shell | The program that reads your commands and starts others | Bash, zsh, fish |
| Command | A program or a part of the shell that does one job | `ls`, `grep`, `cd` |
| Kernel | The core of the system: files, memory, processes, network | Linux |

## The terminal

A terminal knows nothing about commands. It shows letters and colours, and sends your keys to the
program inside. Font, colours, tabs, scrolling, copy and paste belong to it.

Terminals once were devices: a keyboard and a screen, connected to a large computer by a cable.
Today's windows imitate them, so the exact name is *terminal emulator*. The old word lives on in
`tty`, short for teletypewriter. This prints the name of the terminal you're in:

```run
tty
```

```output
/dev/tty…
```

*Console* used to mean the one terminal directly attached to the machine. Now it's mostly another
word for terminal.

## The shell

Inside the terminal runs a shell. It prints the prompt, reads a line, does what the line says, and
prints the prompt again. It's an ordinary program: you can see it in the list of processes, and
start another one inside it.

```run
ps -p $$ -o comm=
bash -c 'echo "I am another shell"'
```

```output
bash
I am another shell
```

`$$` is the process number of the shell you're typing in.

Most of the work is done by other programs. When you type `sort prices.txt`, the shell finds the
program `sort`, starts it with the word `prices.txt`, and waits until it's done. A few commands are
part of the shell itself, because they have to change it. `cd` is one: a separate program could only
change its own folder.

```run
type sort
type cd
```

```output
sort is /usr/bin/sort
cd is a shell builtin
```

## Bash

Bash is one shell among several, and the most common one on Linux. The name is short for
Bourne-again shell, after the author of an earlier Unix shell, Stephen Bourne. It's two things at
once:

- a **command line**: history, Tab, keyboard shortcuts;
- a **programming language**: variables, `if`, loops, functions. A file with such lines is a
  *script*.

zsh, the standard on macOS, is a close relative. `sh` is the small common denominator that both of
them understand. The [guide to Bash, sh and zsh](/guides/bash-sh-zsh/) explains what differs.

## Which shell am I using?

```run
echo "$0"
echo "$SHELL"
```

```output
-bash
/bin/bash
```

`$0` is the shell you're talking to. The dash in front means it's a *login shell*, the first one
after logging in. `$SHELL` is the shell you get when you log in. If you start zsh from Bash,
`$SHELL` still says Bash.

`chsh -s /bin/bash` changes which one you get from the next login on.

## The prompt

```sh
learner@learnbash:~/orders$
```

This is only a text that the shell prints to say it's ready: user, machine, current folder. The last
sign says who you are: `$` for an ordinary user, `#` for root, the administrator. zsh shows `%`.
Bash takes the text from the variable `PS1`, so it looks different on other machines.

When the line isn't complete yet, the prompt is a `>`. The usual reason is a quote that was opened
and not closed.

```run
echo "two
lines"
```

```output
two
lines
```

Close the quote, or press Ctrl+C to drop the line.

## Who is speaking?

| You see | It's from |
|---|---|
| `bash: gerp: command not found` | Bash. It couldn't start anything |
| `ls: cannot access 'x': No such file…` | `ls`. It ran and has a problem |
| `^C` | The terminal, showing that you pressed Ctrl+C |
| Strange signs instead of `é` | The terminal and the program disagree about the encoding |
| Nothing, and no prompt | A command that is still running, or waits for you to type |

The name before the first colon is the answer: ask that program's manual.

## Where SSH fits in

`ssh web01` runs in the shell on your computer. It logs in on the other machine and starts a shell
there, and your terminal now shows that one. The window is still yours; everything you type happens
on the server. The prompt is how you tell them apart, so look at it before you delete something.
`exit` ends the shell on the server and brings you back.

## In short

You type into a terminal. The shell reads the line, and starts commands. The commands ask the kernel
for files and memory. Their output goes back to the terminal, and the shell asks for the next line.
