---
id: shout-or-whisper
title: Upper and lower
module: data-in-bash
concept: "Changing the case of a value"
introduces: ["${ ^^}"]
reuses: ["$1", variables, "[ ]", if, exit, ">&2", cat, quoted variables, tr]
check: state
edit: [apron.sh]
---

## Story

The shop sells kitchen aprons in four sizes. When a customer on the phone asks about one, Lerato types
the size: `./apron.sh L`. The measurements are in `~/aprons`, with one file for each size, and the
files are named in small letters: `l.txt`, `xl.txt`. So the script says `No apron in size L`, and she
tells the customer that they are sold out. That has happened nine times this week.

## Goal

Change `~/apron.sh` so that it doesn't matter how the size is typed. `./apron.sh xl`,
`./apron.sh XL`, `./apron.sh Xl` and `./apron.sh xL` must all print the same: the size in **capital
letters**, and below it the text from `~/aprons/xl.txt`.

```
Size XL
Chest 124 cm, length 92 cm
```

If there is no file for a size, the message has the size in capital letters as well. For
`./apron.sh xxl` it is

```
No apron in size XXL
```

on the error output, with exit status 1. That part works already, apart from the capitals.

Don't rename the files in `~/aprons`.

## Hint 1

The script needs the same size in two forms: small letters to find the file, capitals to show to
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

The most common mistake is one sign instead of two. With `l`, `${1^}` gives `L`, and everything looks
fine. With `xl` it gives `Xl`. Linux is strict about this: for it, `XL.txt`, `Xl.txt` and `xl.txt` are
three different files.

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
