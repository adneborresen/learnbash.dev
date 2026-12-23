---
id: edit-the-file-itself
title: Edit the file itself
module: regex-sed-awk
concept: "Changing a file with sed and keeping the original"
introduces: ["sed -i"]
reuses: ["sed s", grep, diff, "|", quoting]
check: state
---

## Story

From tomorrow, delivery is free for orders over 60 euros, no longer for those over 50. The old amount is
in a dozen places on the website. Last time Kerstin went through them by hand, and for weeks the page
about delivery said one thing and the shopping basket another.

All texts of the website are in one file, `~/website/texts.txt`. The website looks for them there and
nowhere else, so a corrected copy under a new name is no use.

## Goal

Change the file `~/website/texts.txt` itself:

- `over 50 EUR` becomes `over 60 EUR`, everywhere, also where it's on a line twice.
- Everything else stays as it is. That goes for other amounts such as `up to 50 EUR`, `over 150 EUR` and
  `over 500 EUR`, too.
- If something goes wrong, Kerstin wants to be able to go back. So the file as it was must be kept beside it,
  with the name `texts.txt.bak`.

## Hint 1

You have replaced text with a command before. It printed the result and left the file alone. That's a
good first step here as well: get the replacement right on the screen. The same command has an option
that puts the result into the file, and it can keep the original at the same time.

## Hint 2

`sed -i` changes the file itself ("in place") and prints nothing. If an ending follows directly after the
`i`, as in `-i.old`, the original is kept under its name plus that ending.

And don't forget the letter at the end of `s/…/…/` that means "all of them on the line".

## Hint 3

First look at the result without touching the file:

```sh
sed 's/over 50 EUR/over 60 EUR/g' ~/website/texts.txt | grep over
```

If it's right, run the `sed` command once more with `-i.bak` behind the word `sed`, and without the
`grep`.

## Explanation

**`sed -i`** writes the result into the file instead of printing it. With an ending behind the `i`, the
original is kept:

```sh
sed -i.bak 's/over 50 EUR/over 60 EUR/g' ~/website/texts.txt
```

`-i` alone keeps nothing, and there is no undo. So it's worth working in three steps:

1. **Look.** Run `sed` without `-i` and read what comes out.
2. **Change.** Put `-i.bak` in.
3. **Compare.** `diff texts.txt.bak texts.txt` shows every line that has changed, and only those.

If you don't like what you see, `mv texts.txt.bak texts.txt` puts the original back.

What goes wrong most often:

- **`sed '…' texts.txt > texts.txt`** leaves you with an empty file. Bash prepares the file behind the `>`
  before it starts `sed`, and preparing means emptying. When `sed` opens it, there is nothing left to read.
- **`-i .bak`**, with a space, doesn't work. The ending belongs to the `i`. With the space, `sed` takes
  `.bak` for its instructions and says `unknown command`.
- **Running it twice** overwrites the backup. The second time, the "original" is the file you have already
  changed. If you need another attempt, put the original back first.

The replacement deserves a second look, too. `s/50/60/g` would also have changed `150` and `500`. The more
of the surrounding text is in the pattern, the less can happen by accident. Since `sed` says nothing about
what it changed, or whether it found anything at all, the comparison at the end is your only proof.

`sed -i` also takes several files at once: `sed -i.bak 's/…/…/g' *.txt` keeps a backup of each. On a Mac,
`-i` always needs an ending, so you will see `sed -i '' '…'` there. `-i.bak` works on both.
