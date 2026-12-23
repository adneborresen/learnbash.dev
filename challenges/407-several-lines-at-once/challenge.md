---
id: several-lines-at-once
title: "Several lines at once"
module: streams
concept: "A here-document: input typed right below the command"
introduces: ["<<"]
reuses: [cat, ">", "<", quoting, "Ctrl+C"]
check: state
---

## Story

Divya has written a notice for the winter sale. The checkout page shows whatever is in
`~/notice.txt`, and that file doesn't exist yet.

You could write it with one `echo` per line and the right arrow after each. There is a way to hand
over the whole text at once, just as she wrote it.

## Goal

Create `~/notice.txt` with exactly these five lines. The fourth is blank.

```text
WINTER SALE
Every order over $20 ships for free.
Gift cards: $25, $50 or $100.

It's on until 6 January.
```

You may type or paste it. Look at the file afterwards, above all at the prices.

If the terminal shows `>` instead of your usual prompt, Bash is waiting for more lines. That is
normal here. To give up and start again, press <kbd>Ctrl</kbd>+<kbd>C</kbd>.

## Hint 1

`cat` without a file name repeats what it reads from its input. So if you can give it all five
lines as input, a `>` can save them. The arrow `<` takes input from a file. A double arrow takes it
from the lines you type next.

## Hint 2

After `<<` comes a word of your choice, usually `EOF` (end of file). Everything you type on the
following lines is input, until a line contains only that word. Put the word in quotes at the top,
`<<'EOF'`, so that Bash leaves the `$` signs alone.

## Hint 3

The first line is `cat > ~/notice.txt <<'EOF'`. The last one is `EOF`. The notice goes in between:

```sh
cat > ~/notice.txt <<'EOF'
WINTER SALE
  (the other four lines)
EOF
```

Start the text and the last `EOF` at the very beginning of their lines. Then check with
`cat ~/notice.txt`.

## Explanation

This is a **here-document**: the input for a command is right here, below it, instead of in a file.

- `<<'EOF'` says that the input follows, and which word will end it. `EOF` is only a custom; any word
  that isn't a line of your text will do.
- The lines in between go to the command's input, including blank ones and spaces.
- The end word must be **alone on its line**, without a space before or after it. Otherwise Bash
  takes the line for text and goes on waiting.

The `>` that Bash prints in front of each line is its way of saying "go on". It isn't part of the
text.

The quotes around the first `EOF` matter. Without them, Bash treats `$` as the start of a variable
and replaces it before `cat` sees the text. This is the usual mistake, and nothing warns you:

```
Every order over 0 ships for free.
Gift cards: 5, 0 or 00.
```

Bash read `$20` as the variable `$2` and a `0`. `$2` has no value here, so only the `0` was left. With
**`<<'EOF'`** every character stays as it is. There are times when you want the replacement; part 5 shows what variables are for.

A here-document works with every command that reads its input, not only with `cat`:

```sh
sort <<'EOF'
pear
apple
EOF
```

It is most useful where you can't open an editor: in instructions that others paste into their
terminal, and in scripts that create a file. You will meet it in both.
