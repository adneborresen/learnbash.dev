---
id: every-argument
title: Take any number
module: first-scripts
concept: "All arguments at once"
introduces: ["$@", "$#"]
reuses: ["$1", "#!", cp, quoting, echo, "./"]
check: state
edit: [send.sh]
---

## Story

Nikos photographs new products. `~/send.sh` copies a photo into `~/outbox`, where the web designer
picks it up. It takes one photo at a time, and he has forty of them today. Tidy names are not his
strength either: `blue mug.jpg`, `mug (2).jpg`.

## Goal

Change `~/send.sh` so that it takes as many photos as you give it, whether that is one or forty:

```sh
./send.sh kettle.jpg "blue mug.jpg" tray.jpg
```

It must copy every photo it was given into `~/outbox`, under the same name, and then print how many
it was given. The last line of its output must be exactly

```
Photos sent: 3
```

Copy only the photos that were given, and leave the originals where they are. You can press **Check**
without sending any photos: the check sends its own.

## Hint 1

You can't know in advance how many photos there will be, so `$1`, `$2`, `$3` and so on won't do.
`cp` can already copy many files into a folder at once. It only needs all the names.

## Hint 2

`"$@"` stands for all arguments of the script, each one kept in one piece. `$#` is their number.

## Hint 3

The two lines should become:

```sh
cp "$@" ~/outbox/
echo "Photos sent: $#"
```

Try it: `./send.sh kettle.jpg "blue mug.jpg" tray.jpg`, then `ls ~/outbox`.

## Explanation

**`"$@"`** becomes all arguments of the script, as separate words, exactly as they were given.
**`$#`** is how many there are. So with

```sh
./send.sh kettle.jpg "blue mug.jpg" tray.jpg
```

the line `cp "$@" ~/outbox/` runs `cp kettle.jpg "blue mug.jpg" tray.jpg ~/outbox/`, and `$#` is 3.

The double quotes matter. This is what `cp` receives with other ways to write it:

| In the script | Files that `cp` looks for |
|---|---|
| `"$@"` | `kettle.jpg`, `blue mug.jpg`, `tray.jpg` |
| `$@` or `$*` | `kettle.jpg`, `blue`, `mug.jpg`, `tray.jpg` |
| `"$*"` | one file called `kettle.jpg blue mug.jpg tray.jpg` |
| `"$1"` | `kettle.jpg` |

Without quotes, the script works until the first name with a space. That's why it's worth making
`"$@"`, with its quotes, a habit.

The shell replaces patterns before it starts your script. `./send.sh *.jpg` gives the script one
argument for each photo, and it needs no change for that.

If you give no photos at all, `"$@"` disappears completely, and `cp` complains about a
`missing destination file operand`: it sees only `~/outbox/`. The script still prints
`Photos sent: 0`. Soon you'll write scripts that notice such things.
