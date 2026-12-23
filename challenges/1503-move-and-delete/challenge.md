---
id: move-and-delete
title: Move and delete
module: vi
concept: "Moving and deleting in normal mode, and undoing it"
introduces: [dd]
reuses: [":wq", ":q!", cat]
check: state
show_solution: false
---

## Story

The label printer in the warehouse makes one label out of every line in `~/labels.txt`. Zanele has read the list
once more before the big print run and found three things that would have ended up in the bin. She would like
you to correct them now, on the computer beside the printer, and that one has only `vi`.

## Goal

Correct `~/labels.txt`:

- The very last label, `Teapot, green, 0.6 l`, has to go. It is sold out. The one with 0.9 l stays.
- The very first line has a comma too many: `Cup, blue,, 0.2 l` must become `Cup, blue, 0.2 l`.
- `Bowl, white, 16 cm` is in the list twice. Once is enough.

All other labels stay as they are, in the same order. Save the file.

The list is longer than your screen.

## Hint 1

There is nothing to write this time, only something to take away. So you don't need insert mode: normal mode has a
command for deleting one letter and another for a whole line, and also one that takes back what you did last. You
can try them out without fear.

Move around with the arrow keys. For the first and the last line of a long file, there are shortcuts.

## Hint 2

These work in normal mode, without `:` and without <kbd>Enter</kbd>:

| Key | Does |
|---|---|
| `x` | deletes the letter under the cursor |
| `dd` | deletes the whole line |
| `u` | undoes the last change |
| `G` | goes to the last line |
| `gg` | goes to the first line |

`G` is a capital letter: <kbd>Shift</kbd>+<kbd>g</kbd>.

## Hint 3

Open `vi ~/labels.txt`. `G` takes you to the last line, and `dd` deletes it. With `gg` you are back at the top. Go to
one of the two commas with → and press `x` once. Then go down with ↓ to one of the two white bowls of 16 cm, and press
`dd` once.

Look at what is left before you save it with `:wq`.

## Explanation

Normal mode seems odd at first. But most of the work on a file isn't writing: you go to a place and change something
there. That's what this mode is for, and the letters are its shortcuts.

| Go to | Key |
|---|---|
| the first line, the last line | `gg`, `G` |
| line 12 | `12G`, or `:12` and <kbd>Enter</kbd> |
| the start, the end of the line | `0`, `$` |
| the next word, the word before | `w`, `b` |

| Change | Key |
|---|---|
| delete the letter under the cursor | `x` |
| delete the line, three lines | `dd`, `3dd` |
| delete to the end of the line | `D` |
| undo the last change | `u` |

`u` works several times in a row and goes back one change after the other. `:q!` is the big version of it: everything
since you last saved.

`dd` is more like "cut" than "delete", by the way. `vi` remembers the line, and `p` ("put") brings it back below the
line where the cursor is now. So `dd`, a few steps down and `p` move a line to another place. `yy` remembers a line
without deleting it, to copy it.

What usually goes wrong:

- **`dd` once too often.** After it, the cursor is on the next line, or on the one above if there is no next one. So
  a second `dd` deletes a line that you wanted to keep. In this list, that would have been the other green
  teapot. Watch the screen, and press `u` if it was too much.
- **Caps Lock is on.** Then every letter is another command: `J` joins two lines, `D` deletes the rest of a line. If
  `vi` does things that you can't explain, check that key first, then press `u` until all is well.
- **You are in insert mode.** Then you see `dd` or `x` in the text. Delete the letters, press <kbd>Esc</kbd>, and try
  again.
