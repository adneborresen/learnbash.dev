---
title: exec
description: Replaces the shell with another program, or redirects the output of the rest of a script.
category: Shell built-ins
keywords: [replace process, log a whole script, redirect all output, file descriptor, container entrypoint]
usage: exec [COMMAND [ARGUMENT]...] [REDIRECTION]...
options:
  - flags: ["-a"]
    arg: NAME
    text: Tell the program that this is its name.
  - flags: ["-c"]
    text: Start the program with an empty environment.
  - flags: ["-l"]
    text: Start the program as a login shell, by putting a dash in front of its name.
related: [syntax/redirect-output, syntax/redirect-errors, commands/tee, commands/source, guides/processes-and-signals, guides/scripts-in-containers-and-ci]
exercises: []
setup: |
  cat > nightly.sh <<'EOF'
  #!/bin/bash
  exec > nightly.log 2>&1
  echo "copying orders"
  cp orders.csv backup/
  echo "finished"
  EOF
  cat > start.sh <<'EOF'
  #!/bin/bash
  echo "preparing"
  exec echo "the server runs"
  echo "you never see this"
  EOF
  printf 'desk;140\nlamp;25\n' > prices.csv
---

`exec` has two uses that have little to do with each other.

## Send all output of a script to a file

With only a redirection, `exec` changes where the output goes *from here on*. One line replaces a `>> file`
after every command:

```run
cat nightly.sh
bash nightly.sh
cat nightly.log
```

```output
#!/bin/bash
exec > nightly.log 2>&1
echo "copying orders"
cp orders.csv backup/
echo "finished"
copying orders
cp: cannot stat 'orders.csv': No such file or directory
finished
```

Nothing appeared on the screen: results and errors are in the log. `exec >> nightly.log 2>&1` adds to the log
instead of replacing it. To see the output *and* keep it:

```sh
exec > >(tee -a nightly.log) 2>&1
```

## Hand over to another program

With a command, `exec` starts it *instead of* the shell. The shell is gone, so nothing after it runs:

```run
cat start.sh
bash start.sh
```

```output
#!/bin/bash
echo "preparing"
exec echo "the server runs"
echo "you never see this"
preparing
the server runs
```

It's used in small start scripts that prepare something and then run the real program. The program keeps the
script's process ID and gets the signals meant for it directly, which is why start scripts of containers end
with `exec "$@"`.

## Keep a file open

Files are opened under a number. 0, 1 and 2 are the normal input, output and error output; you can use 3 to 9
yourself:

```run
exec 3< prices.csv
read -r line <&3; echo "first: $line"
read -r line <&3; echo "then: $line"
exec 3<&-
```

```output
first: desk;140
then: lamp;25
```

`exec 3< FILE` opens it for reading, `exec 3> FILE` for writing, and `exec 3<&-` closes it. Each `read` goes
on where the last one stopped, because the file stays open. `flock` uses the same trick to hold a lock.

## Usual mistakes

- **Typing `exec ls` at the prompt closes the terminal**: `ls` replaced your shell, and then it ended.
  Redirections at the prompt are harder to notice: after `exec > log.txt`, commands no longer show anything.
  `exec > /dev/tty` repairs it.
- **`exec` in `find -exec` is something else**: an option of `find` that runs a command for each file.
- **Commands after `exec program` never run**, including your clean-up: a `trap … EXIT` isn't carried out
  either.
