---
id: pick-a-word
title: Pick a word
module: regex-sed-awk
concept: "Printing selected fields of every line with awk"
introduces: [awk]
reuses: [cut, head, "|", ">", quoting]
check: state
---

## Story

There is a time clock at the staff door. Everybody holds a badge to it in the morning, and it writes a
line into `~/clock.txt`: the number of the badge, the name, the time and the door. The columns are lined
up with spaces, so that people can read them easily.

Rania does the wages. Her program can read a list too, but all it wants is the time and the name.

## Goal

Save the time and the name from every line of `~/clock.txt` to `~/arrivals.txt`, in the same order of
lines. On each line, the **time comes first**, then **one space**, then the name:

```
07:45 Amara
```

Leave `~/clock.txt` as it is.

First look at the file, and at what you get with a command you know:
`cut -d " " -f 3 ~/clock.txt | head`

## Hint 1

To `cut`, every single space is a separator. Between two columns there may be two spaces or ten, so for
`cut` the time is in another field on nearly every line. You need a tool that takes all the spaces between
two words for one gap.

## Hint 2

`awk` splits every line into words and numbers them: `$1` is the first, `$2` the second, and so on. How
many spaces there are doesn't matter. `awk '{ print $4 }' FILE` prints the fourth word of every line.

You can print several words, in any order, with a comma between them.

## Hint 3

The time is the third word, the name the second. `awk '{ print $3 }' ~/clock.txt` prints only the times.
Add a comma and the other word, and save the result to `~/arrivals.txt`.

## Explanation

`awk` is a language of its own, made for tables. Like `sed`, it goes through its input line by line, and
runs your program for each line. The program stands between the single quotes, and in it, the braces hold
what is to be done with a line:

```sh
awk '{ print $3, $2 }' ~/clock.txt
```

Before it runs the program, `awk` cuts the line into **fields**. Any number of spaces or tabs counts as
one gap, and spaces at the beginning of the line don't count at all:

```
   7  Amara        07:45  front
  12  Bartholomew  07:50  back
  $1  $2           $3     $4
```

Two more names are useful: `$0` is the whole line, and `$NF` is the last field, however many there are.
A field that doesn't exist is empty. You get no error message for it.

**The comma matters.** It puts one space between the two values:

| Program | Prints |
|---|---|
| `{ print $3, $2 }` | `07:45 Amara` |
| `{ print $3 $2 }` | `07:45Amara` |
| `{ print $3 " by " $2 }` | `07:45 by Amara` |
| `{ print "$3" }` | `$3`, because double quotes make it plain text |

**So do the single quotes.** In `awk`, `$2` is the second field. In Bash, `$2` is the second argument of
a script. The two have nothing to do with each other. Inside double quotes, Bash replaces its own `$2`
before `awk` starts, usually by nothing. Out of `{ print $2 }` comes `{ print }`, and that prints the whole
line. In single quotes, `awk` gets every character as you typed it.

`cut` or `awk`? `cut` is right when there is exactly one separator between two fields, such as a `;`. For
columns that are lined up with spaces, use `awk`, and also when you want another order: `cut -f 3,2`
prints field 2 before field 3 all the same.

The output of many commands is lined up like this, for example that of `ls -l`. So
`ls -l | awk '{ print $5, $9 }'` lists sizes and names, as long as there are no spaces in the names.

There are several versions of `awk`: here and on many servers it is GNU `awk`, on Ubuntu usually `mawk`, and
a Mac has one of its own. What this part shows works in all of them.
