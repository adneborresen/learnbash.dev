---
title: "Shebang: `#!/bin/bash`"
description: The first line of a script says which program runs it, so that you can start it by its name.
category: Basics
keywords: ["#!", hashbang, first line of a script, interpreter, "/usr/bin/env bash", "bin bash", "#!/bin/bash"]
related: [commands/chmod, errors/bad-interpreter, guides/bash-sh-zsh, guides/script-template, guides/where-commands-come-from, guides/your-first-script]
exercises: [save-your-commands, script-wont-start]
setup: |
  printf '10:02 192.0.2.7 200\n10:05 192.0.2.9 404\n' > visits.log
---

## The first line of a script

`#!` and the path of a program, as the very first line of the file:

```run
cat > greet.sh <<'END'
#!/bin/bash
echo "Good morning, $1"
END
chmod +x greet.sh
./greet.sh Ada
```

```output
Good morning, Ada
```

When you start `./greet.sh`, Linux reads this line and runs `/bin/bash ./greet.sh Ada`. The line has two
conditions: it's the first one in the file, and the file is executable (`chmod +x`).

## `/bin/bash` or `/usr/bin/env bash`?

| First line | Which Bash runs |
|---|---|
| `#!/bin/bash` | The one in `/bin`. Right on practically every Linux server. |
| `#!/usr/bin/env bash` | The first `bash` in your `PATH`. |

The second form helps on a Mac: its `/bin/bash` is the very old version 3.2, and a newer one
that you installed yourself lies somewhere else. It also works on systems without `/bin/bash`, such as FreeBSD.

## `#!/bin/sh` is a different language

`sh` is a smaller, older shell. On Debian, Ubuntu and this machine it isn't Bash, and things that Bash
knows, such as arrays, are errors there:

```run
cat > parcels.sh <<'END'
#!/bin/sh
parcels=(small large)
echo "${parcels[1]}"
END
chmod +x parcels.sh
./parcels.sh
```

```output
./parcels.sh: line 2: syntax error: unexpected "("
```

Write `#!/bin/bash` unless the script has to run where there's no Bash.

## It's ignored when you name the program

`bash SCRIPT` runs the file with Bash, whatever its first line says. The file doesn't need to be
executable for this.

```run
bash parcels.sh
```

```output
large
```

It follows that `sh SCRIPT` runs a Bash script with the wrong shell.

## Other programs

The line works for every program that reads a script from a file and takes `#` for a comment: Python, Perl,
awk.

```run
cat > addresses <<'END'
#!/usr/bin/awk -f
{ print $2 }
END
chmod +x addresses
./addresses visits.log
```

```output
192.0.2.7
192.0.2.9
```

## Usual mistakes

- **No such line, or something before it.** After an empty line or a space, `#!` is an ordinary comment. The
  file then runs with Bash if you start it from Bash, but with `sh` if cron does. Some programs refuse it with
  `Exec format error`.
- **`cannot execute: required file not found`** (only Bash 5.2 says so; others: `bad interpreter`). The program in the first
  line doesn't exist. Either the path has a typing mistake, or the file comes from Windows and an invisible
  character follows `bash`. With `env`, the message is `env: ‘bash\r’: No such file or directory`.
  `sed -i 's/\r$//' SCRIPT` removes the character. More on
  [bad interpreter](/errors/bad-interpreter/).
- **Options after `env bash`.** Linux passes everything after the program as one argument, so
  `#!/usr/bin/env bash -x` looks for a program called `bash -x`. Put `set -x` on the second line instead.
- **`Permission denied`.** The file isn't executable yet: `chmod +x SCRIPT`.
