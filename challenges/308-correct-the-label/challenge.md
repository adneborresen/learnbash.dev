---
id: correct-the-label
title: "Correct the label"
module: clean-export
concept: "Replacing text with sed"
introduces: ["sed s"]
reuses: [grep, ">", quoting, "~"]
check: state
---

## Story

A furniture supplier has sent its product list, `~/furniture.txt`. It writes the colour the American
way, `Gray`. The shop's website is British: customers there filter by `Grey`, and at the moment
these products don't show up.

One of the brands on the list is called Grayson. That is a name, so it keeps its spelling.

## Goal

Save a corrected copy of the list as `~/furniture-uk.txt`. The colour `Gray` must read `Grey`
everywhere, also when it appears two or three times on a line. The brand `Grayson` and everything
else stay as they are.

Leave `~/furniture.txt` unchanged.

## Hint 1

You need to replace a piece of text, not single characters. Compare the colour with the brand name:
which character always comes directly after the colour, but not after `Gray` in `Grayson`?

## Hint 2

`sed 's/OLD/NEW/' FILE` prints the file with OLD replaced by NEW, but only the first one on each
line. With a `g` after the last slash (for "global") it replaces all of them. OLD and NEW may
contain spaces.

## Hint 3

Run `sed 's/Gray /Grey /g' ~/furniture.txt > ~/furniture-uk.txt`, with a space after both words.
Then check the result with `grep Gray ~/furniture-uk.txt`: only lines with the brand should be left.

## Explanation

**`sed`** (stream editor) edits text on its way through. The command you use most is `s`, for
substitute:

```
s/Gray /Grey /g
│ │     │     └ all of them, not only the first on each line
│ │     └ the new text
│ └ the pattern to look for
└ substitute
```

The three slashes belong to the command. If you forget the last one, you get
``unterminated `s' command``.

What happens to a line such as `Dining chair, Gray seat, Gray legs`:

| Command | Result |
|---|---|
| `s/Gray /Grey /` | `Dining chair, Grey seat, Gray legs` |
| `s/Gray /Grey /g` | `Dining chair, Grey seat, Grey legs` |

Without `g`, the result looks right on most lines. The missed ones only show up when you search for
the old text in the new file, and that check takes a second.

The other common mistake is replacing too much. `s/Gray/Grey/g` turns Grayson into Greyson, because
`sed` looks for characters, not for words. Give it a little of what is around the text, here the
space, so that only the right places match.

OLD is a pattern, like in `grep`: `.`, `*`, `^` and `$` have their special meaning. NEW is ordinary
text, except for `\` and `&`. If the text itself contains a slash, use another character to separate
the parts: `s|and/or|or|`.

`sed` prints the edited text and leaves the file alone. Part 11 shows how to edit a file directly.
