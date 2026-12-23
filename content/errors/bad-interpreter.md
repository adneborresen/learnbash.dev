---
title: "bad interpreter: No such file or directory"
description: The program named in the first line of the script (after "#!") isn't there. A typo, another path, or Windows line endings.
category: Scripts
keywords: ["cannot execute: required file not found", "/bin/bash^M: bad interpreter", "/usr/bin/env: No such file or directory", "bash\\r", shebang, "script exists but no such file", "bad interpreter: Permission denied"]
related: [syntax/shebang, errors/no-such-file-or-directory, errors/permission-denied, commands/env]
exercises: [save-your-commands, permission-denied]
setup: |
  printf '#!/usr/local/bin/bash\necho "3 orders today"\n' > report.sh
  printf '#!/bin/bash\r\necho "backup done"\r\n' > backup.sh
  printf '#!/usr/bin/env python3\nprint("hello")\n' > hello.py
  printf '#!/bin/bash\necho "ready"\n' > start.sh
  chmod +x report.sh backup.sh hello.py start.sh
---

## What it means

The first line of a script, `#!` and a path, names the program that runs it: the interpreter. If there is no such program,
the script can't be started, although it's there itself:

```run
./report.sh
```

```output
-bash: ./report.sh: cannot execute: required file not found
```

The "required file" is the interpreter. Those are the words of newer versions of Bash on many systems. Others name it, which is clearer:

```
bash: ./report.sh: /usr/local/bin/bash: bad interpreter: No such file or directory
```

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

For Bash scripts, `#!/bin/bash` is right on nearly every Linux system. If the program is in different places on different machines,
use `#!/usr/bin/env bash`. `env` looks for it in the folders of `PATH`.

## The path looks right: Windows line endings

```run
./backup.sh
head -n 1 backup.sh | cat -A
```

```output
-bash: ./backup.sh: cannot execute: required file not found
#!/bin/bash^M$
```

`^M` is an invisible character that Windows puts at the end of each line. So the script asks for a program
called `/bin/bash^M`. Other versions show it: `/bin/bash^M: bad interpreter`. Remove it from all lines:

```run
sed -i 's/\r$//' backup.sh
./backup.sh
```

```output
backup done
```

If it comes back, set your editor to "LF" line ends. In a Git repository, a line `*.sh text eol=lf` in the file
`.gitattributes` keeps them that way.

## env: No such file or directory

Here `env` was found, but it can't find the program after it:

```run
./hello.py
```

```output
env: ‘python3’: No such file or directory
```

Python isn't installed on this page's machine. Install the program, or correct its name: many systems have `python3` but no
`python`. If it works in your terminal and not in a cron job, `PATH` is different there.

`env: ‘bash\r’: No such file or directory` is again about line endings.

## bad interpreter: Permission denied

The interpreter exists but may not be run. Mostly the path is that of a folder, or of a file without the permission `x`. The
script can also be on a disk that is mounted with `noexec`; start it with `bash SCRIPT` then.

## Without the first line

If you name the interpreter yourself, the first line is only a comment. That's a quick way to
find out whether the rest of the script works:

```run
bash start.sh
```

```output
ready
```

## Usual mistakes

- **Something before `#!`.** It has to be the very first thing in the file: no empty line, no space. Some
  Windows editors put an invisible mark (BOM) there.
- **A space in the path**, as in a virtual environment for Python inside a folder like `my project`. The path ends at the
  space.
- **Smaller systems.** Alpine Linux, often used for containers, comes without Bash. Install it with
  `apk add bash`, or write the script for `/bin/sh`.
