---
id: match-the-whole-line
title: "Start and end"
module: clean-export
concept: "Matching at the start or the end of a line"
introduces: ["^ $"]
reuses: [grep, cat, ">", quoting, "~"]
check: state
---

## Story

The help desk writes one line per message to `~/helpdesk.txt`:

```
type;order;note;state
```

Teodora takes over today. She wants two lists: all the returns, and everything that is still open.
The words `RETURN` and `OPEN` also turn up in the middle of some lines, because customers write
them in their notes.

## Goal

Make two files from `~/helpdesk.txt`:

- `~/returns.txt`: every line whose **type**, at the start of the line, is `RETURN`
- `~/open.txt`: every line whose **state**, at the end of the line, is `OPEN`

Keep complete lines, in the same order. An open return belongs in both files. Leave
`~/helpdesk.txt` unchanged.

## Hint 1

`grep RETURN ~/helpdesk.txt` finds the word anywhere, also in a customer's note. You need to tell
`grep` where in the line the word must be.

## Hint 2

Two characters in a pattern stand for a place instead of a character: `^` is the start of the line,
`$` is the end. `^` goes before the text, `$` goes after it. Put the pattern in single quotes, so
that Bash passes it on untouched.

## Hint 3

Run `grep '^RETURN' ~/helpdesk.txt > ~/returns.txt` for the first list. For the second, use the
pattern `'OPEN$'` and save to `~/open.txt`. Check both files with `cat`.

## Explanation

`^` and `$` are called **anchors**. They don't match a character, they match a place:

| Pattern | Finds lines that |
|---|---|
| `RETURN` | contain `RETURN` anywhere |
| `^RETURN` | start with `RETURN` |
| `OPEN$` | end with `OPEN` |
| `^OPEN$` | are exactly `OPEN`, with nothing before or after it |
| `^$` | are empty: the start is followed directly by the end |

Think of where the place is when you write them: the start comes before the text, the end after it.
`$OPEN` finds nothing here.

Searching for `RETURN;` instead looks like a way out, but this line would slip through:

```
QUESTION;20395;Did you get my RETURN;CLOSED
```

Why single quotes? `$` means something to Bash too (part 5 shows what). Inside **single quotes**
Bash leaves every character alone, so the pattern reaches `grep` as you typed it. Double quotes
don't protect a `$`: `"$OPEN"` would reach `grep` as an empty pattern, which is found on every line.
So single quotes are a good habit for all patterns.

If `OPEN$` finds nothing although you can see the word at the end of a line, something invisible
comes after it: a space, or the extra character that Windows programs put at the end of each line.

The anchors are pattern characters. With `grep -F` they would be ordinary text again.
