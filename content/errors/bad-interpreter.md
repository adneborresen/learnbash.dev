---
title: "bad interpreter: No such file or directory"
description: The program named in the first line of the script (after "#!") isn't there. A typo, another path, or Windows line endings.
category: Scripts
keywords: ["cannot execute: required file not found", "/bin/bash^M: bad interpreter", "env: No such file or directory", "bash\\r", shebang, "script exists but no such file", "bad interpreter: Permission denied", "pip: bad interpreter", "file exists but not found alpine"]
related: [syntax/shebang, errors/no-such-file-or-directory, errors/permission-denied, commands/env, commands/ldd]
exercises: [save-your-commands, script-wont-start]
setup: |
  printf '#!/usr/local/bin/bash\necho "3 orders today"\n' > report.sh
  printf '#!/bin/bash\r\necho "backup done"\r\n' > backup.sh
  printf '#!/usr/bin/env python3\nprint("hello")\n' > hello.py
  printf '#!/bin/bash\necho "ready"\n' > start.sh
  chmod +x report.sh backup.sh hello.py start.sh
---

## What it means

The first line of a script, `#!` and a path, names the program that runs it: the interpreter. If there
is no such program, the script can't be started, although it's there itself:

```run
./report.sh
```

```output
-bash: ./report.sh: cannot execute: required file not found
```

The "required file" is the interpreter. Those are the words of Bash 5.2, which is on many
servers today. Older versions and 5.3 name it, which is clearer, and so does zsh, the shell of a Mac:

```
bash: ./report.sh: /usr/local/bin/bash: bad interpreter: No such file or directory
zsh: ./report.sh: bad interpreter: /usr/local/bin/bash: no such file or directory
```

In `sh`, it's only `./report.sh: not found`.

Look at the first line of the script:

```run
head -n 1 report.sh
```

```output
#!/usr/local/bin/bash
```

## The path is wrong

`type -p` shows where the program really is on this machine:

```run
type -p bash
```

```output
/bin/bash
```

Correct the first line of the script, in an editor or like this:

```run
sed -i '1s|.*|#!/bin/bash|' report.sh
./report.sh
```

```output
3 orders today
```

For Bash scripts, `#!/bin/bash` is right on nearly every Linux system. If the program is in different
places on different machines, use `#!/usr/bin/env bash`. `env` looks for it in the folders of `PATH`.

## The path looks right: Windows line endings

```run
./backup.sh
head -n 1 backup.sh | cat -A
```

```output
-bash: ./backup.sh: cannot execute: required file not found
#!/bin/bash^M$
```

`^M` is an invisible character that Windows puts at the end of each line. So the script asks for a
program called `/bin/bash^M`. Other versions show it: `/bin/bash^M: bad interpreter`. Remove it from all
lines:

```run
sed -i 's/\r$//' backup.sh
./backup.sh
```

```output
backup done
```

If it comes back, set your editor to "LF" line ends. In a Git repository, a line `*.sh text eol=lf` in
the file `.gitattributes` keeps them that way.

## env: No such file or directory

Here `env` was found, but it can't find the program after it:

```run
./hello.py
```

```output
env: ‘python3’: No such file or directory
```

Python isn't installed on this page's machine. Install the program, or correct its name: many systems
have `python3` but no `python`. If it works in your terminal and not in a cron job, `PATH` is different
there.

`env: ‘bash\r’: No such file or directory` is again about line endings.

## bad interpreter: Permission denied

The interpreter exists but may not be run. Mostly the path is that of a folder, or of a file without the
permission `x`. In older versions of Bash, it also appears when the script is on a disk that is mounted
with `noexec`; start it with `bash SCRIPT` then.

## It isn't a script but a program

If a program that isn't a script gives this message, `No such file or directory` or `not found`, although
it's clearly there, it needs a second program to start it, the *loader*, and this system doesn't have it.
The usual case is a program made for Debian or Ubuntu on Alpine Linux, for example in a container: Alpine
has another C library (musl instead of glibc). Get the version for Alpine or musl, or use a container
based on Debian.

`head -c 4 FILE` shows which of the two it is: `#!/b` for a script, `ELF` for a program.

## Without the first line

If you name the interpreter yourself, the first line is only a comment. That's a quick way to find out
whether the rest of the script works:

```run
bash start.sh
```

```output
ready
```

## Usual mistakes

- **Something before `#!`.** It has to be the very first thing in the file: no empty line, no space.
  Some Windows editors put [an invisible mark (BOM)](/guides/characters-and-bytes/#a-mark-at-the-beginning-the-bom) there, and the message is
  `line 1: #!/bin/bash: No such file or directory`.
- **A virtual environment for Python that was moved or renamed.** Its programs, such as `pip`, still name
  the old folder in their first line. Create the environment again. A space in the folder's name has the
  same effect: the path ends there.
- **Smaller systems.** Alpine Linux, often used for containers, comes without Bash. Install it with
  `apk add bash`, or write the script for `/bin/sh`.
