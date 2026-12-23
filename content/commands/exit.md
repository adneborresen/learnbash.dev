---
title: exit
description: Ends the shell or script and reports whether it succeeded, as a number from 0 to 255.
category: Shell built-ins
keywords: [quit, stop a script, exit code, return code, close the terminal, log out]
usage: exit [NUM]
options: []
related: [syntax/exit-status, commands/trap, syntax/functions, syntax/strict-mode]
exercises: [say-when-it-fails, did-it-work, it-carried-on]
setup: |
  cat > check-stock.sh <<'EOF'
  #!/bin/bash
  if [[ ! -f $1 ]]; then
    echo "$0: no such stock list: $1" >&2
    exit 1
  fi
  echo "checking $1"
  EOF
  printf 'desk 12\n' > stock.txt
  chmod +x check-stock.sh
---

## Leave a script early

`exit` ends the script on the spot. The number after it is the **exit status**, which tells whoever
started the script how it went: 0 means success, anything else means failure.

```run
cat check-stock.sh
./check-stock.sh stock.txt; echo "exit status: $?"
./check-stock.sh stick.txt; echo "exit status: $?"
```

```output
#!/bin/bash
if [[ ! -f $1 ]]; then
  echo "$0: no such stock list: $1" >&2
  exit 1
fi
echo "checking $1"
checking stock.txt
exit status: 0
./check-stock.sh: no such stock list: stick.txt
exit status: 1
```

A script without `exit` ends with the status of its last command. So does `exit` without a number: it
passes on the status of the command before it.

## Which number?

| Status | Used for |
|---|---|
| 0 | success |
| 1 | something went wrong |
| 2 | the command was used wrongly, such as with an unknown option |
| 3 to 125 | your own meanings; write them down in the script's help |
| 126, 127 | the shell's own: found but can't be run, not found |
| 128 + n | ended by signal n: 130 is Ctrl+C, 137 is a forced kill, 143 a normal one |

The number is what `if`, `&&` and `||` look at:

```run
./check-stock.sh stick.txt 2> /dev/null || echo "ask the warehouse"
```

```output
ask the warehouse
```

Only 0 to 255 are possible. Larger numbers wrap around, so 256 becomes 0, which means success:

```run
bash -c 'exit 256'; echo $?
```

```output
0
```

## Close the terminal

At the prompt, `exit` closes the shell: the window, an SSH connection, or the `sudo -i` you were in. Ctrl+D
on an empty line does the same.

If it answers `There are stopped jobs`, programs paused with Ctrl+Z are still there. Look at them with
`jobs`. A second `exit` closes the shell and ends them.

## Clean up on the way out

A `trap` on `EXIT` runs however the script ends, also through `exit` in the middle:

```run
bash -c 'trap "echo cleaning up" EXIT; echo working; exit 3'
```

```output
working
cleaning up
```

## Usual mistakes

- **`cd backup || echo "no folder"; rm *.tar`** still deletes: only `echo` depends on `cd`. Use
  `cd backup || exit 1`.
- **`exit` inside `( … )` or a pipeline** only leaves that part, because it runs in its own copy of the shell. The
  script goes on.
- **`exit` in a function ends the whole script.** Use `return` to leave only the function.
- **`exit` in a file you `source`** closes your terminal. Use `return` there too.
- **`exit -1`** isn't possible in every shell; Bash turns it into 255. Write a number from 1 to 125.
