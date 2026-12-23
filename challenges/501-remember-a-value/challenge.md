---
id: remember-a-value
title: Remember a value
module: your-shell
concept: "Variables: a name for a value"
introduces: [variables]
reuses: [mkdir, echo, ">", ">>", quoting, "~"]
check: state
---

## Story

A parcel for Lisbon is ready to go. Its tracking code has to appear in three places. Last week
someone copied such a code by hand, got one digit wrong, and the parcel was lost for four days.

## Goal

The tracking code is `TRK-2027-0314-LIS-88412`. Type it only once: save it in a **variable** called
`code`, and let the shell fill it in from then on. At the end there is:

- a folder `~/parcels/TRK-2027-0314-LIS-88412`
- in that folder a file `label.txt` with one line: `Parcel TRK-2027-0314-LIS-88412`
- one new last line in `~/parcels/log.txt`: `TRK-2027-0314-LIS-88412 packed`

The lines that are already in `log.txt` stay as they are.

## Hint 1

The shell can remember a piece of text under a name you choose. First give the text a name, then use
the name with a dollar sign wherever the text should go.

## Hint 2

`code=TRK-2027-0314-LIS-88412` saves the text. There is no space on either side of the `=`. After
that, Bash replaces `$code` with the text before it runs a command. `echo $code` shows you what it
has remembered.

## Hint 3

After `code=TRK-2027-0314-LIS-88412`, run these three:

```sh
mkdir ~/parcels/$code
echo "Parcel $code" > ~/parcels/$code/label.txt
echo "$code packed" >> ~/parcels/log.txt
```

## Explanation

A **variable** is a name for a value. `code=TRK-2027-0314-LIS-88412` sets it, **`$code`** reads it.

Bash replaces `$code` first and runs the command afterwards. `mkdir` never sees a dollar sign:

| You type | What the command gets |
|---|---|
| `echo $code` | `TRK-2027-0314-LIS-88412` |
| `echo "Parcel $code"` | `Parcel TRK-2027-0314-LIS-88412` |
| `echo 'Parcel $code'` | `Parcel $code` |
| `echo code` | `code` |

The third row is the difference between the two kinds of quotes. Both keep spaces together, but only
double quotes let Bash fill in variables. In single quotes every character stays as it is.

Two mistakes to know:

- **Spaces around the `=`.** With `code = TRK-…` Bash thinks `code` is a command and answers
  `code: command not found`.
- **A name that isn't set.** `$Code` and `$cod` are other names than `$code`. Bash doesn't complain,
  it puts in nothing at all. So look with `echo $code` before you rely on a value.

A name consists of letters, digits and `_`, and doesn't start with a digit. When such a character
follows directly, use braces to show where the name ends: `${code}_old`. Without them Bash would
look for a variable called `code_old`.

The shell forgets its variables when you close the terminal.
