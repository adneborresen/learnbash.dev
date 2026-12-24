---
title: How do I show the progress of a script?
description: Show how far a script is with a counter that changes in place, a progress bar, or a sign of life while one long command runs.
category: Inside a script
keywords: [progress bar, percentage, spinner, counter, overwrite line, carriage return, how far is it, loading animation, pv]
related: [commands/pv, commands/printf, howto/measure-the-time, howto/print-in-colour, commands/watch, howto/tell-me-when-it-is-done, howto/menu-with-windows]
exercises: []
setup: |
  mkdir -p photos
  for n in 01 02 03 04 05; do echo "photo $n" > "photos/lamp $n.jpg"; done
---

```sh
printf '\r%d of %d' "$n" "$total" >&2
```

`\r` sends the cursor back to the start of the line, so each number is written over the one before. Progress
goes to the error output (`>&2`): then you see it while the result of the script goes into a file or a pipe.

```run
cat > pack.sh <<'END'
#!/bin/bash
set -euo pipefail
progress() {
  if [[ -t 2 ]]; then printf '\r%d of %d' "$1" "$2" >&2; fi
}
files=(photos/*.jpg)
n=0
for file in "${files[@]}"; do
  n=$(( n + 1 ))
  progress "$n" "${#files[@]}"
  gzip -kf "$file"
done
if [[ -t 2 ]]; then echo >&2; fi
echo "packed $n photos"
END
bash pack.sh
bash pack.sh 2> errors.log
```

```output
…5 of 5
packed 5 photos
packed 5 photos
```

The numbers before the last one are gone, because each was overwritten.

In a log or in cron, the same line a thousand times is only noise. `[[ -t 2 ]]` is true when the error output is
a terminal, so the second run shows no progress. The `echo` after the loop moves on to a new line.

If the text gets shorter from one step to the next, for example because it contains the file name, the end of
the old one stays. `'\r\e[K'` instead of `'\r'` clears the line first.

## A bar

Only the function changes. It makes a line of spaces of the right length, and turns them into `#`:

```run
progress() {
  local filled=$(( $1 * 20 / $2 )) bar
  printf -v bar '%*s' "$filled" ''
  printf '\r[%-20s] %3d%%' "${bar// /#}" "$(( $1 * 100 / $2 ))" >&2
}
for n in {1..8}; do progress "$n" 8; sleep 0.2; done; echo
```

```output
…[####################] 100%
```

## One command that takes long

If a single command does all the work, a script can't know how far it is. Look for an option first:
`rsync --info=progress2`, `dd status=progress`, `curl -#`. `pv` (often to be installed first) shows how much
goes through a pipe: `pv big.sql | gzip > big.sql.gz`.

Otherwise, give a sign of life while the command runs in the background:

```run
cat > wait-for.sh <<'END'
#!/bin/bash
set -euo pipefail
sleep 3 &
pid=$!
trap 'kill "$pid" 2> /dev/null || true' EXIT
while kill -0 "$pid" 2> /dev/null; do
  printf '.' >&2
  sleep 1
done
echo >&2
wait "$pid"
echo "finished"
END
bash wait-for.sh
```

```output
…
finished
```

`sleep 3` stands for the long command. `kill -0` sends nothing; it only asks whether the process still exists.
`wait` at the end takes over the exit status, so that a failure of the command stops the script. The line with
`trap` is for Ctrl+C: a command in the background doesn't notice it, and would go on without the script.

## Usual mistakes

- **`echo -n "\r…"`** prints `\r` as text. Use `printf`.
- **The progress is in the result file.** It went to the normal output. Add `>&2`.
- **Showing it too often.** For a hundred thousand lines, the output takes longer than the work. Show every
  hundredth: `if (( n % 100 == 0 )); then …; fi`.
