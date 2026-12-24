---
title: less
description: Shows a file or a command's output page by page, and lets you scroll and search.
category: Reading files
keywords: [read long file, scroll, page through file, pager, search in file, view file, more, quit less, exit less, leave less]
usage: less [OPTION]... [FILE]...
options:
  - flags: ["-N", "--LINE-NUMBERS"]
    text: Show the number of each line.
  - flags: ["-S", "--chop-long-lines"]
    text: Cut long lines at the edge of the screen instead of wrapping them; the arrow keys scroll sideways.
  - flags: ["-i", "--ignore-case"]
    text: Ignore upper and lower case when searching, unless the search contains a capital letter.
  - flags: ["-I", "--IGNORE-CASE"]
    text: Always ignore upper and lower case when searching.
  - flags: ["-R", "--RAW-CONTROL-CHARS"]
    text: Show colours in the text instead of codes such as ESC[31m.
  - flags: ["-F", "--quit-if-one-screen"]
    text: Print the text and quit at once if it fits on one screen.
  - flags: ["-M", "--LONG-PROMPT"]
    text: Show the file name, the lines and the position in percent at the bottom.
  - flags: ["-X", "--no-init"]
    text: Leave the text on the screen after quitting.
  - flags: ["-p", "--pattern"]
    arg: PATTERN
    text: Open the file at the first line that matches this pattern.
  - flags: ["-s", "--squeeze-blank-lines"]
    text: Show several empty lines in a row as one.
  - flags: ["+F"]
    text: Start at the end of the file and show new lines as they are added.
  - flags: ["+G"]
    text: Start at the end of the file.
related: [commands/cat, commands/tail, commands/grep, commands/man, guides/read-logs]
exercises: [read-the-memo, read-the-manual]
setup: |
  awk 'BEGIN {
    for (i = 1; i <= 300; i++) {
      kind = (i % 37 == 0) ? "ERROR payment: timeout" : "INFO  page served"
      printf "%02d:%02d %s\n", 8 + int(i / 60), i % 60, kind
    }
  }' > app.log
---

## Open a file

```sh
less app.log
```

The text fills the screen and the prompt is gone until you quit. **Press `q` to quit.** Scrolling and
searching never change the file. To try the keys, press **Open a terminal** above and type this command: the file
is there.

## Move around

| Key | Moves |
|---|---|
| Space, Page Down | one screen forward |
| `b`, Page Up | one screen back |
| `d`, `u` | half a screen forward, back |
| Enter, `j`, ↓ | one line forward |
| `k`, ↑ | one line back |
| `g`, `G` | to the start, to the end |
| `50g` | to line 50 |
| ← and → | sideways, for long lines |

`(END)` at the bottom means that there is no more text. `less` doesn't quit there by itself.

## Search

| Key | Does |
|---|---|
| `/ERROR` and Enter | searches forward for `ERROR` |
| `?ERROR` and Enter | searches back |
| `n`, `N` | goes to the next match, the previous match |
| `&ERROR` and Enter | shows only the lines that match; `&` and Enter shows all again |
| Esc, then `u` | switches the highlighting of matches off and on |

After a search back with `?`, `n` goes on backwards and `N` forwards.

Upper and lower case matter. Type `-i` and Enter inside `less` to ignore them. The search text is a regular
expression, so `/ERROR|WARN` finds both words.

To open a file directly at the first match:

```sh
less +/ERROR app.log
```

## Long output of a command

Send it through a pipe. You can then scroll and search in it, and the output doesn't rush past:

```sh
ps aux | less
grep -r TODO . | less
```

Error messages don't go through the pipe. Write `2>&1 | less` to include them. If the colours disappear, the
command switched them off because it doesn't print to a screen:
`grep --color=always TODO app.log | less -R`.

## Follow a growing log

`less +F app.log` shows new lines as they arrive, like `tail -f`. Press Ctrl+C to stop following: then you can
scroll and search. `F` starts following again.

## Other useful keys

| Key | Does |
|---|---|
| `-N` and Enter | shows or hides line numbers; other options work the same way |
| `=` | shows where you are in the file |
| `:n`, `:p` | next, previous file, when you opened several |
| `h` | shows all keys; `q` leaves the help |

`man` shows its pages in `less`, so these keys work there too.

## Settings that stay

Options you always want go into the variable `LESS`, for example in `~/.bashrc`:

```sh
export LESS='-iR'
```

## Usual mistakes

- **The terminal seems stuck, with a `:` or `(END)` at the bottom.** That is `less`, perhaps opened by `man` or
  `git log`. Press `q`.
- **`may be a binary file. See it anyway?`** The file isn't text. Press `n`.
- **`Missing filename`.** `less` needs a file name, or a command's output through a pipe.
