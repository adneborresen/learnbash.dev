---
title: The words of the command line
description: "A glossary of Bash and Linux: about 100 words such as shell, path, pipe, inode, exit status and daemon, each explained in a sentence or two."
category: Start here
keywords: [glossary, dictionary, terminology, definitions, meaning of words, jargon, vocabulary, linux terms, bash terms]
related: [guides/symbols, guides/what-is-linux, guides/terminal-shell-bash, guides/first-ten-commands, guides/linux-folders, guides/cheat-sheet]
exercises: [look-around, ask-for-help]
---

The words you meet in guides, manual pages and error messages. Many have a page of their own, where you can
try what's behind them.

## Command line

- **Terminal**: The window you type in. It shows text and passes on your keys to the program inside. See
  [terminal, shell, Bash](/guides/terminal-shell-bash/).
- **Shell**: The program inside the terminal that reads your commands and starts other programs. Bash, zsh and
  fish are shells.
- **Bash**: The shell most Linux systems use, and the language of most shell scripts.
- **Command line**: The place where you type commands, or one line of them. *CLI* stands for command line
  interface: a program that's used this way.
- **Prompt**: The text a shell prints when it's ready for the next command, often with your name, the
  machine and the folder. It ends in `$` (in zsh: `%`), or in `#` for the administrator. In instructions,
  `$` or `#` at the start of a line often stands for the prompt. Don't type it.
- **Command**: A word the shell can run. Usually it's the name of a program. It can also be a built-in, a
  function or an alias. [`type`](/commands/type/) says which.
- **Built-in**: A command that's part of the shell, such as `cd`. Its help comes from `help cd`, not from `man`.
- **Alias**: A short name for a longer command, such as `ll` for `ls -l`. See [alias](/commands/alias/).
- **Argument**: A word after the command's name. `cp -r photos /backup` has three: `-r`, `photos` and `/backup`.
- **Option**: An argument that changes how a command works. It begins with a dash: `-l`, `--all`. Also called
  *flag* or *switch*.
- **Operand**: An argument that isn't an option: what the command works with, such as a file name. See
  [missing operand](/errors/missing-operand/).
- **Manual page**: The description of a command on the machine itself: `man ls`. See
  [get help](/guides/get-help/).
- **History**: The list of commands you typed before. The up arrow walks through it. See
  [history](/commands/history/).

## Files and folders

- **Directory**: A place that contains files and other directories. *Folder* means the same.
- **Path**: The way to a file through the folders, such as `/home/ada/notes.txt`. An *absolute* path begins
  with `/` and leads to the same file wherever you are. A *relative* path begins where you are now: `notes.txt`,
  `../old`.
- **Working directory**: The folder you're in. Relative paths start there. `pwd` prints it.
- **Home folder**: Your own folder, usually `/home/YOUR-NAME`. `~` is short for it.
- **Root directory**: The top folder `/`, which contains all others. Not the same as `/root`, the home folder of
  the user root.
- **Hidden file**: A file whose name begins with a dot, such as `.bashrc`. `ls` only shows it with `-a`. It's
  not protected, just out of sight.
- **Wildcard**: A character that stands for others in file names, also called *glob*: `*.jpg` is every name that
  ends in `.jpg`. Bash puts the matching names in its place before the command starts. See
  [wildcards](/syntax/glob/).
- **Symbolic link**: A small file that points to another path. Opening it opens the target. Also called
  *symlink*. See [ln](/commands/ln/).
- **Hard link**: A second name for the same file. The content is only deleted when the last name is gone and no
  program has the file open.
- **Inode**: The entry in which a file system keeps what it knows about a file: owner, permissions, times and
  where the content is. The name isn't in it, but in the folder. Inodes can run out while there's still space.
  See [disk full](/guides/disk-full/).
- **File system**: The way files are organised on a disk, such as ext4 or XFS. Also a disk, or a part of one,
  that's organised like that (`df` lists them), or the whole tree of folders below `/`.
- **Mount**: To make a disk appear as a folder. Everything below that folder, the *mount point*, is then on that
  disk. See [mount](/commands/mount/).
- **Byte**: The unit for sizes. A plain letter takes one byte. `K`, `M` and `G` mean about a thousand, a million and
  a billion of them.
- **Archive**: One file that contains many, with their folders. `.tar.gz` and `.zip` are archives. See
  [tar](/commands/tar/).
- **Checksum**: A short code calculated from a file's content. If one byte changes, so does the code. See
  [sha256sum](/commands/sha256sum/).
- **Binary**: A program in the processor's own code, not readable as text. Also any file that isn't text.
- **Configuration file**: A text file with the settings of a program. Those of the system are in `/etc`.

## Input and output

- **Standard output**: Where a command writes its results. That's the terminal, unless you send it somewhere
  else. Short: *stdout*, number 1.
- **Standard error**: Where a command writes errors and other messages. It's separate, so that errors don't get
  mixed into results. Short: *stderr*, number 2.
- **Standard input**: Where a command reads from when it gets no file: the keyboard, a pipe or a file after `<`.
  Short: *stdin*, number 0.
- **Redirection**: Sending output into a file. `>` replaces what's in the file, `>>` adds to it. `<` takes the
  input from a file. See [output, errors and pipes](/guides/output-errors-and-pipes/).
- **Pipe**: The character `|`. It makes the output of one command the input of the next. See [pipe](/syntax/pipe/).
- **Filter**: A command that reads text, changes or selects it, and writes the result, such as `sort`. Filters
  are made for pipes.
- **File descriptor**: The number under which a process knows an open file. 0, 1 and 2 are the three standard
  ones.
- **End of file**: The point where there's nothing more to read. Short: *EOF*. At the keyboard, Ctrl+D says so.
- **Here-document**: Several lines of input written directly into a script, between `<<END` and `END`. See
  [here-document](/syntax/here-document/).

## Scripts

- **Script**: A text file with commands that a shell runs one after another.
- **Shebang**: The first line of a script, such as `#!/bin/bash`. It says which program runs the file. See
  [shebang](/syntax/shebang/).
- **Interpreter**: A program that reads and runs scripts: Bash for shell scripts, Python for Python scripts.
- **Syntax**: The rules for how a line has to be written. A *syntax error* means that Bash couldn't
  understand the line, so it didn't run it. The lines above it may already have run.
- **Token**: One of the pieces Bash cuts a line into: a word, or a sign such as `;`, `(` or `|`. See
  [unexpected token](/errors/unexpected-token/).
- **Variable**: A name for a value: `city=Oslo`, then `$city`. See [variables](/syntax/variables/).
- **Environment variable**: A variable that's passed on to the programs a shell starts, such as `PATH`. See
  [environment variables](/syntax/environment-variables/).
- **PATH**: The list of folders where the shell looks for programs. See
  [where commands come from](/guides/where-commands-come-from/).
- **String**: A value that's text, such as `Oslo`. For Bash, `42` is one as well.
- **Expansion**: What Bash does with a line before it runs the command: it fills in the values of variables, the
  names that match a wildcard, the output of `$( )` and more. See
  [how Bash reads a line](/guides/how-bash-reads-a-line/).
- **Quoting**: Putting text in quotes, so that Bash takes it as one word. Between `' '`, every character stays as
  it is. Between `" "`, `$` still works. See [quoting](/guides/quoting/).
- **Escape**: To take away the special meaning of one character with a backslash: `\$` is just a dollar sign.
- **Word splitting**: Bash cuts the value of a variable without quotes into several words, at spaces, tabs and
  line breaks. That's why file names with spaces break many scripts. See [word splitting](/syntax/word-splitting/).
- **Command substitution**: `$(command)` stands for the output of the command. See
  [command substitution](/syntax/command-substitution/).
- **Exit status**: The number a command ends with, from 0 to 255. 0 means success. Any other number means failure,
  or the answer "no": `grep` ends with 1 when it finds nothing. `$?` holds the one of the last command. Also
  *exit code* or *return code*. See [exit status](/syntax/exit-status/).
- **Condition**: What `if` and `while` decide by. In Bash that's a command: exit status 0 counts as true.
- **Loop**: Lines that run again and again, for each item of a list or as long as a condition is true. See
  [for](/syntax/for-loop/) and [while](/syntax/while-loop/).
- **Function**: Several lines under a name of their own, called like a command. See
  [functions](/syntax/functions/).
- **Parameter**: Bash's general word for what has a value: a variable, a *positional parameter* such as `$1` (the
  first argument of a script or function) or a special one such as `$?`. See
  [positional parameters](/syntax/positional-parameters/).
- **Array**: A variable with a list of values. See [arrays](/syntax/arrays/).
- **Subshell**: A copy of the shell that runs a part of the commands. What changes in it, such as variables or the
  folder, is gone at the end. See [subshell](/syntax/subshell/).
- **Strict mode**: The line `set -euo pipefail`. It makes a script stop at many errors that it would otherwise
  ignore. See [strict mode](/guides/strict-mode/).
- **Dry run**: A test in which a script or command only says what it would do.
- **Idempotent**: Safe to repeat: the second run changes nothing more. `mkdir -p` is, `mkdir` isn't.
- **Race condition**: An error that depends on timing. It only happens when two programs do something at the same
  moment, such as writing the same file.
- **POSIX**: A standard for systems like Unix, such as Linux and macOS. A *POSIX script* only uses what every shell
  that follows the standard knows, not only Bash. See
  [Bash, sh and zsh](/guides/bash-sh-zsh/).

## Working with text

- **Regular expression**: A pattern that describes text: `^[0-9]+$` is a line of digits only. Short: *regex*. Not
  the same as a wildcard. See [wildcards and regular expressions](/guides/wildcards-and-regular-expressions/).
- **Field**: One column of a line: the part between two separators.
- **Separator**: The character between two fields: a comma in CSV files, a colon in `/etc/passwd`. Also *delimiter*.
- **Newline**: The invisible character at the end of a line, written `\n`. Files from Windows have `\r\n`, which
  confuses many commands. See [bad interpreter](/errors/bad-interpreter/).
- **UTF-8**: The usual way to store text, in which one letter can take several bytes. See
  [Characters and bytes](/guides/characters-and-bytes/).
- **Locale**: The settings for language and region. They decide how `sort` orders letters and how dates look.
- **JSON**: A text format for data with names and nested lists, used by most web services. See
  [jq](/commands/jq/).
- **CSV**: A table as a text file: one line for each row, commas between the columns. See
  [read CSV and JSON](/guides/read-csv-and-json/).

## Processes

- **Process**: A program while it runs. The same program can run as many processes. See
  [processes and signals](/guides/processes-and-signals/).
- **PID**: The number of a process. `kill` and many other commands need it. The first process of a system or a
  container has the number 1.
- **Parent process**: The process that started another one, its *child*. For a command you type, it's the shell.
- **Foreground**: Where a command runs that the shell waits for, and that gets what you type. In the *background*
  a command runs while you go on with the next one. See [background](/syntax/background/).
- **Job**: A command line that the shell started and still knows about. See [jobs](/commands/jobs/).
- **Signal**: A short message to a process, such as "stop, please" (`TERM`) or "stop at once" (`KILL`). A program
  can ignore the first, but not the second. Ctrl+C sends one as well (`INT`).
- **Service**: A program that runs in the background all the time and waits for work, such as a web server. Also
  called *daemon*. That's why many of their names end in `d`: `sshd`, `crond`.
- **systemd**: The program that starts and watches the services on most Linux systems. See
  [systemctl](/commands/systemctl/).
- **Cron job**: A command that the service cron starts at fixed times. See [cron](/guides/cron/).
- **Zombie**: A process that has ended, but whose parent hasn't asked for its exit status yet. It uses no
  processor time and hardly any memory.
- **Orphan**: A process whose parent ended before it. It runs on, and a system process such as systemd becomes its
  new parent.
- **Load average**: How many processes were running or waiting for a processor or a disk, on average over the last
  1, 5 and 15 minutes. If it stays above the number of processors, there's more work than the machine can do at
  once. See [uptime](/commands/uptime/).

## Users and permissions

- **root**: The administrator of a Linux system, who may do everything. Also *superuser*.
- **sudo**: Runs one command as root, if you're allowed to. See [sudo](/commands/sudo/).
- **Group**: Several users who share permissions.
- **Permissions**: Who may read (`r`), write (`w`) and execute (`x`) a file: its owner, its group and everybody
  else. See [permissions](/guides/permissions/).
- **Executable**: A file that may be run as a program, because its `x` permission is set. See
  [chmod](/commands/chmod/).
- **Mode**: The permissions as a number, such as 644 or 755.

## Machines and networks

- **Kernel**: The core of the system. It gives programs their share of memory, processor, disk and network. Linux,
  strictly speaking, is a kernel.
- **Unix**: The system from the 1970s that Linux was modelled on. macOS is a descendant of it.
- **Distribution**: Linux with everything that makes it a usable system, such as Ubuntu, Debian or Fedora. This
  site's machine runs Alpine Linux.
- **Package**: A program with its files, ready to install. A *package manager* such as `apt` fetches and updates
  them. See [apt](/commands/apt/).
- **Server**: A program that answers requests from others, or the machine it runs on. The program that asks is the
  *client*.
- **Host**: A machine on a network. Its name is the *host name*.
- **localhost**: The name of the machine you're on, as seen from itself. Its address is 127.0.0.1 or ::1.
- **IP address**: The number of a machine on the network, such as 192.0.2.17 or 2001:db8::1. See
  [ip](/commands/ip/).
- **Port**: The number that says which program on a machine a connection is for: 22 for SSH, 443 for HTTPS. See
  [ss](/commands/ss/).
- **DNS**: The service that finds the IP address for a name. See [dig](/commands/dig/).
- **SSH**: The usual way to work on another machine: an encrypted connection to a shell there. See
  [ssh](/commands/ssh/).
- **Key pair**: Two files that belong together and replace a password for SSH. The *private* key stays with you, the
  *public* one goes to the server. See [SSH keys](/guides/ssh-keys/).
- **Status code**: The number a web server answers with: 200 for fine, 404 for not found, 500 for an error on the
  server.
- **Firewall**: Rules that say which connections are let through.
- **Log**: What a program writes down about its work, line by line, in a file or in systemd's journal. See
  [read logs](/guides/read-logs/).
- **Virtual machine**: A complete computer, simulated by a program. The Linux machine on this site is one, inside
  your browser.
- **Container**: Programs with their own files and network, separated from the rest, but running on the same kernel.
  [Docker](/guides/docker-basics/) is the best-known tool for it.
