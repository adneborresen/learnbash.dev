---
id: one-line-of-input
title: "One line of input"
module: streams
concept: "A here-string: one piece of text as input"
introduces: ["<<<"]
reuses: ["<", "<<", quoting, "|", echo, tr, "Ctrl+C"]
check: answer
answer_label: "Pick-up code"
expected_answer: "562928"
---

## Story

Customers who collect their order at the shop get a pick-up code. `~/pickup.sh` works it out from the
customer's name. It reads the names from its input, usually from the list of the day, `~/today.txt`.

Someone is at the counter who has lost the mail with the code: Thandiwe van der Merwe. The order is
from last week, so the name isn't in today's list.

## Goal

Find the pick-up code for `Thandiwe van der Merwe` and enter it.

See first how it normally works, with `./pickup.sh < ~/today.txt`. Read the names carefully: two of
them look very much like this one.

## Hint 1

`./pickup.sh "Thandiwe van der Merwe"` only waits, because the script looks at its input and not at
the words after its own name. You could write a file with one line, or a whole here-document. For a
single line there is something shorter.

## Hint 2

You know `<` for a file and `<<` for the lines below the command. Three arrows, `<<<`, take the text
that follows, right there on the same line. This name contains spaces, so it needs quotes.

## Hint 3

Run `./pickup.sh <<< "Thandiwe van der Merwe"`. The script prints the name and its code. Check that
the whole name is there.

## Explanation

**`<<<`** gives a command one piece of text as its input. This is called a **here-string**. Bash adds
a newline at the end, so the command sees one complete line.

Now you know the whole family:

| Sign | The command reads | Example |
|---|---|---|
| `< name` | the contents of a file | `./pickup.sh < today.txt` |
| `<< word` | the lines below, until that word | `./pickup.sh <<'EOF'` |
| `<<< text` | the text itself | `./pickup.sh <<< "Hugo Laurent"` |

Two mistakes are common, and both give a code that looks fine:

- **A file name after `<<<`:** in `./pickup.sh <<< today.txt`, the input is the name of the file,
  9 characters. Bash doesn't open any file, and the script works out a code for a customer called
  "today.txt".
- **No quotes:** in `./pickup.sh <<< Thandiwe van der Merwe`, only `Thandiwe` is the input. The other
  words become ordinary arguments of the script.

The output shows the name next to the code. That is how you notice.

`echo "Thandiwe van der Merwe" | ./pickup.sh` gives the same result with what you knew before. The
here-string is shorter, and it is handy for trying a command on one line before you let it loose on a
whole file:

```sh
tr a-z A-Z <<< "blue enamel teapot"
```

Bash and a few other shells understand `<<<`. The simpler `sh` on many systems doesn't.
