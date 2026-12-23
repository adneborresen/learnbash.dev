---
title: How do I wait for a key press in a script?
description: "Press any key to go on: read one key without Enter in Bash, tell keys apart, also the arrow keys, and stop waiting after some seconds."
category: Inside a script
keywords: [press any key to continue, pause script, wait for keypress, read single character, read -n1, without enter, arrow keys bash, detect key, bash pause, countdown]
related: [commands/read, howto/ask-yes-or-no, syntax/case, commands/stty, syntax/select, howto/menu-with-windows]
exercises: [ask-the-user, choose-a-path]
---

```sh
read -rsn1 -p "Press any key to go on "; echo
```

`-n1` ends the reading after one character, without Enter. `-s` hides it, `-p` shows the text, and `-r` leaves a backslash
alone. `echo` begins a new line afterwards. Ctrl+C still ends the script, and Shift or Ctrl alone don't count as keys.

## Which key was it?

Give a variable. The empty `IFS=` in front lets a space through:

```run
cat > menu.sh <<'END'
#!/bin/bash
echo "a: all orders   n: new orders   q: quit"
IFS= read -rsn1 key
case $key in
  a) echo "All orders" ;;
  n) echo "New orders" ;;
  q) echo "Bye" ;;
  '') echo "That was Enter" ;;
  *) echo "No such choice: $key" ;;
esac
END
printf 'n' | bash menu.sh
printf 'x' | bash menu.sh
```

```output
a: all orders   n: new orders   q: quit
New orders
a: all orders   n: new orders   q: quit
No such choice: x
```

The keys come through a pipe here, so that the example runs by itself. Start `bash menu.sh` to press them.

## Arrow keys

They send several characters: Up is Esc, `[` and `A`, in some terminals with `O` instead of `[`. `read -n1` takes only the
first, and the others would answer the next question. So after Esc, fetch the rest, which is there at once:

```run
cat > arrows.sh <<'END'
#!/bin/bash
IFS= read -rsn1 key
if [[ $key == $'\e' ]]; then
  read -rsn5 -t 0.05 rest
  key+=$rest
fi
case $key in
  $'\e[A' | $'\eOA') echo "up" ;;
  $'\e[B' | $'\eOB') echo "down" ;;
  $'\e') echo "Esc" ;;
esac
END
printf '\e[A' | bash arrows.sh
printf '\e' | bash arrows.sh
```

```output
up
Esc
```

`$'\e'` is the Esc character. `-t 0.05` waits a twentieth of a second at most, so Esc alone works too. Right ends in `C`,
Left in `D`.

## Go on after some seconds

`-t` sets a limit. `read` succeeds when a key was pressed, and fails when the time is up:

```run
cat > start.sh <<'END'
#!/bin/bash
if read -rsn1 -t 2 -p "Starting in 2 seconds, any key stops it "; then
  echo; echo "Stopped."
  exit 1
fi
echo; echo "Starting."
END
sleep 3 | bash start.sh
printf 'x' | bash start.sh
```

```output

Starting.

Stopped.
```

`sleep` stands for somebody who presses nothing. In this form, the script also starts by itself when nobody is there.

## Without a terminal

In cron, `read` has no keyboard and fails at once. With `set -e`, that ends the script. Ask only when there's a terminal:

```sh
if [[ -t 0 ]]; then
  read -rsn1 -p "Press any key to go on "; echo
fi
```

When the script gets data through a pipe, `read` would take the first character of it. Read from the keyboard instead:
`read -rsn1 < /dev/tty`.

## Usual mistakes

- **It doesn't wait.** A key pressed earlier, while the script was busy, counts too. Throw such keys away first:
  `while read -rsn1 -t 0.01; do :; done`.
- **`read: Illegal option -s`**: the script runs with `sh`, which knows neither `-s` nor `-n`. Use `#!/bin/bash`, or ask
  for Enter: `read -r _`.
- **On a Mac**, zsh has other options: `read -sk1`. Its Bash is version 3.2, where `-t` takes only whole seconds.
- **"Any key" before something dangerous.** That's no question. [Ask for yes or no](/howto/ask-yes-or-no/).
