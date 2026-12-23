---
title: "While loop: `while …; do … done`"
description: Repeats commands as long as a condition is true, or with until as long as it is false.
category: Loops and functions
keywords: [bash while loop, until loop, infinite loop, while true, repeat until, retry, wait for, do while]
related: [syntax/for-loop, syntax/read-lines, syntax/break-continue, commands/sleep, commands/watch]
exercises: [until-it-works, line-by-line, endless-loop, roman-numerals, wait-for-port]
setup: |
  cat > upload.sh <<'EOF'
  #!/bin/bash
  echo x >> .tries
  (( $(wc -l < .tries) >= 3 ))
  EOF
  chmod +x upload.sh
  printf 'desk\nlamp\n' > products.txt
---

## A complete example

```run
left=3
while (( left > 0 )); do
  echo "boxes left: $left"
  left=$(( left - 1 ))
done
```

```output
boxes left: 3
boxes left: 2
boxes left: 1
```

The condition is checked before each round. When it's false from the start, the loop doesn't run at all.
Something inside must change the condition, here `left`.

After `while` comes a command, as after [`if`](/syntax/if/): `(( … ))` for numbers, `[[ … ]]` for text and
files, or any program. The loop goes on as long as it succeeds.

## Try again until it works

`until` is the opposite of `while`: it repeats as long as the command *fails*. `upload.sh` stands for something
that doesn't always work:

```run
until ./upload.sh; do
  echo "failed, trying again"
  sleep 1
done
echo "uploaded"
```

```output
failed, trying again
failed, trying again
uploaded
```

If it never works, this never ends. In a script, set a limit:

```run
rm .tries
tries=0
until ./upload.sh; do
  tries=$(( tries + 1 ))
  if (( tries >= 2 )); then
    echo "giving up after $tries tries"
    break
  fi
  sleep 1
done
```

```output
giving up after 2 tries
```

Always put a `sleep` into a loop that waits. Without it, the loop keeps a processor busy all the time.

## Read a file line by line

```run
while IFS= read -r line; do
  echo "product: $line"
done < products.txt
```

```output
product: desk
product: lamp
```

`read` takes one line at a time and fails at the end of the file, which ends the loop. More about it in
[Read lines](/syntax/read-lines/).

## An endless loop

`true` always succeeds, so this runs until you press Ctrl+C:

```sh
while true; do
  date
  sleep 5
done
```

Inside, `break` leaves the loop. This is also how you check a condition at the *end* of a round, for which Bash
has no form of its own:

```run
n=7
while true; do
  n=$(( n * 2 ))
  (( n > 50 )) && break
done
echo "$n"
```

```output
56
```

## Usual mistakes

- **The loop never ends.** Nothing in it changes the condition. Press Ctrl+C, and print the variable in each
  round to see what happens.
- **A variable is empty after the loop.** In `cat list | while read -r line; do count=…; done`, the loop runs in
  a copy of the shell, and what it sets is lost. Write `while …; done < list`.
- **`while [ $n < 5 ]`** reads from a file called `5`, which gives `5: No such file or directory`. Write
  `(( n < 5 ))` or `[ "$n" -lt 5 ]`.
- **`while (( n = 5 ))`** sets `n` to 5 each time and never ends. Compare with `==`.
- **Waiting for a file or a server for ever.** Count the tries, or put `timeout 60` in front of a single command.
