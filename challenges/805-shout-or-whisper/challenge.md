---
id: shout-or-whisper
title: Upper and lower
module: data-in-bash
concept: "Changing the case of a value"
introduces: ["${ ^^}"]
reuses: ["$1", variables, "[ ]", if, exit, ">&2", cat, quoted variables, tr]
check: state
edit: [customs.sh]
---

## Story

Parcels to countries outside the European Union need a customs note. The notes are in `~/customs`, in
one file per country, and the files are named after the country codes, in small letters: `no.txt` for
Norway, `ch.txt` for Switzerland. Lerato types the code from the address, `./customs.sh NO`, and gets
`No note for NO`. So this morning six parcels left without one.

## Goal

Change `~/customs.sh` so that it doesn't matter how the code is typed. `./customs.sh no`,
`./customs.sh NO`, `./customs.sh No` and `./customs.sh nO` must all print the same: a title with the
code in **capital letters**, and below it the text from `~/customs/no.txt`.

```
Customs note for NO
Value in kroner. Attach the invoice twice.
```

If there is no file for a country, the message has the code in capital letters as well. For
`./customs.sh jp` it is

```
No note for JP
```

on the error output, with exit status 1. That part works already, apart from the capitals.

Don't rename the files in `~/customs`.

## Hint 1

The script needs the same code in two forms: small letters to find the file, capitals to show to
people. You have used `tr` for that, on a whole file. For a value in a variable, Bash has something
shorter.

## Hint 2

`${name^^}` is the value of `name` in capital letters: think of arrows that point up. `${name,,}` is the
value in small letters. With a single `^` or `,`, only the first letter changes.

## Hint 3

Two new lines at the top make the rest easy:

```sh
upper=${1^^}
lower=${1,,}
```

Use `"$lower"` in both places where the script looks at the file, and `$upper` in both texts.

## Explanation

Four forms change the case of a value while Bash fills it in:

| You write | With `name="nEW york"` | |
|---|---|---|
| `${name^^}` | `NEW YORK` | all letters up |
| `${name,,}` | `new york` | all letters down |
| `${name^}` | `NEW york` | only the first letter up |
| `${name,}` | `nEW york` | only the first letter down |

The variable itself keeps its value. Digits, spaces and signs don't change.

The most common mistake is one sign instead of two. With `no`, `${1^}` gives `No`, and on a quick look
that seems almost right. Linux doesn't think so: for it, `No.txt`, `NO.txt` and `no.txt` are three
different files.

The same idea helps wherever people type something. Bring it into one form first, then compare:

```sh
if [[ ${answer,,} == yes ]]; then
```

That accepts `yes`, `Yes` and `YES`.

`^^` and `,,` exist since Bash 4. The Bash that comes with macOS is older: it answers `bad substitution`.
If a script has to run there too, use `tr`:

```sh
upper=$(echo "$1" | tr '[:lower:]' '[:upper:]')
```
