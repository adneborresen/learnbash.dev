---
title: wait
description: Waits until commands in the background have finished and reports how they ended.
category: Shell built-ins
keywords: [run in parallel, background process, wait for all, join processes, exit status of background job]
usage: wait [-n] [ID]...
options:
  - flags: ["-n"]
    text: Wait only for the next one to finish, whichever it is, and return its exit status.
  - flags: ["-p"]
    arg: NAME
    text: Put the ID of the one that finished into this variable. Used together with -n.
  - flags: ["-f"]
    text: Wait until it has really ended, not only until its state changes.
related: [syntax/background, commands/jobs, guides/parallel, commands/sleep, syntax/special-variables]
exercises: [wait-for-it, in-the-background]
setup: |
  cat > check.sh <<'EOF'
  #!/bin/bash
  sleep "$2"
  echo "$1: checked"
  [[ $1 != web02 ]]
  EOF
  cat > all.sh <<'EOF'
  #!/bin/bash
  ./check.sh web01 1 & first=$!
  ./check.sh web02 2 & second=$!
  wait "$first";  echo "web01 ended with $?"
  wait "$second"; echo "web02 ended with $?"
  EOF
  cat > together.sh <<'EOF'
  #!/bin/bash
  ./check.sh web01 2 &
  ./check.sh web03 1 &
  wait
  echo "all servers checked"
  EOF
  chmod +x ./*.sh
---

## Do several things at once, then go on

`&` starts a command in the background and the script goes straight on. `wait` stops until all of them are
done:

```run
cat together.sh
./together.sh
```

```output
#!/bin/bash
./check.sh web01 2 &
./check.sh web03 1 &
wait
echo "all servers checked"
web03: checked
web01: checked
all servers checked
```

The two checks took 2 seconds together, not 3. The output comes in the order they finish.

## Did each of them work?

`wait` without an ID always succeeds, even if every command failed. To know, remember each process ID (`$!` is
the ID of the latest background command) and wait for them one by one:

```run
cat all.sh
./all.sh
```

```output
#!/bin/bash
./check.sh web01 1 & first=$!
./check.sh web02 2 & second=$!
wait "$first";  echo "web01 ended with $?"
wait "$second"; echo "web02 ended with $?"
web01: checked
web01 ended with 0
web02: checked
web02 ended with 1
```

The order doesn't matter: if a command ended earlier, `wait` returns its exit status at once.

For any number of commands, collect the IDs in an array:

```sh
pids=()
for server in "${servers[@]}"; do
  ./check.sh "$server" & pids+=("$!")
done

failed=0
for pid in "${pids[@]}"; do
  wait "$pid" || failed=$((failed + 1))
done
echo "$failed failed"
```

## Not more than four at a time

`wait -n` waits for whichever finishes first. That keeps a limited number running (Bash 4.3 or newer):

```sh
for file in *.jpg; do
  while (( $(jobs -rp | wc -l) >= 4 )); do wait -n; done
  convert "$file" "small/$file" &
done
wait
```

`xargs -P 4` does the same in one line, when the work is a single command.

## Usual mistakes

- **`pid 1234 is not a child of this shell`**: you can only wait for what this same shell started, not for
  other people's processes or those of another script. The exit status is 127.
- **Forgetting `wait` at the end.** The script ends, and its background commands are still working, or are
  reported as done when they aren't.
- **`cmd & && next`** is a syntax error: `&` already ends the command. Write `cmd & next`.
- **`wait 5` doesn't pause for five seconds.** That's `sleep 5`.
- **Ctrl+C ends the script, but not its background commands**: a script starts those so that they ignore it.
  With `trap 'kill $(jobs -p)' EXIT` near the top, they end together.
