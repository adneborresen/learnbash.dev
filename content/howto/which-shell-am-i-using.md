---
title: How do I find out which shell I'm using?
description: "Ask the process itself: ps -p $$ shows whether you're in Bash, zsh or sh. Why $SHELL can be wrong, and how to switch."
category: Programs and the machine
keywords: [bash or zsh, current shell, check shell, "echo $SHELL", which shell, bash version, change default shell, chsh]
related: [guides/terminal-shell-bash, guides/bash-sh-zsh, syntax/shebang, syntax/special-variables]
exercises: [save-your-commands]
---

```run
ps -p $$ -o comm=
```

```output
bash
```

`$$` is the process number of the shell you're typing in, and `ps` prints the name of that process. It works in Bash,
zsh and `sh`. In fish, an error message about `$$` tells you the same.

## Why not `$SHELL`?

`$SHELL` is the shell that you get when you log in. It stays the same when you start another one:

```run
sh -c 'ps -p $$ -o comm=; echo "SHELL is $SHELL"'
```

```output
sh
SHELL is /bin/bash
```

`echo "$0"` is shorter and right at the prompt, where it says `bash` or `-bash`. In a script, `$0` is the name of the
script.

## Which version of Bash?

```run
echo "$BASH_VERSION"
```

```output
5.…-release
```

`bash --version` can show another one: it starts the first `bash` in your `PATH`. On a Mac, that's often the point.
`/bin/bash` there is version 3.2, from 2007.

## Which shell runs my script?

Not the one you type in. `./report.sh` is run by the program in its first line, such as `#!/bin/bash`, and `sh report.sh`
by `sh`, whatever the first line says. A script that needs Bash can check it:

```run
cat > report.sh <<'END'
#!/bin/bash
if [ -z "$BASH_VERSION" ]; then
  echo "Please run this with bash." >&2
  exit 1
fi
echo "This is Bash."
END
sh report.sh
bash report.sh
```

```output
Please run this with bash.
This is Bash.
```

## Change it

`chsh -s /bin/bash` sets the shell for the next login. The file `/etc/shells` lists which ones are allowed. To use Bash
only now, type `bash`, and `exit` to come back.

## Usual mistakes

- **`ps: command not found`**, or `unrecognized option: p`, in a small container: `cat /proc/$$/comm` prints the same name.
- **Settings in the wrong file.** zsh, the usual shell on a Mac, reads `~/.zshrc` and not `~/.bashrc`.
- **`echo $BASH_VERSION` prints an empty line**: then it isn't Bash.
- **The `$$` in double quotes in `sh -c "…"`** is replaced by the outer shell. Use single quotes, as above.
