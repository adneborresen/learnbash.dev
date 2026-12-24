---
id: throw-it-away
title: "Throw it away"
module: streams
concept: "Discarding output with /dev/null"
introduces: ["/dev/null"]
reuses: ["2>", find, nano, "./", "~"]
check: state
---

## Story

Sometimes an upload to the photo server breaks off and leaves half a file behind, with a name that
ends in `.part`. Every night the script `~/leftovers.sh` searches `/srv/photos` for them, and whatever
it prints is mailed to Tomasz.

There are usually two or three such files. But the search also meets dozens of private customer
folders that it may not open, and complains about each one. Tomasz has stopped reading the mail.

## Goal

Change `~/leftovers.sh` so that it prints **only the files it finds**. The error messages should
disappear for good: not printed, and not saved in a file either.

Run it first with `./leftovers.sh` to see what the mail looks like. The script is a text file with
two lines: `#!/bin/bash`, which stays as it is, and one command. Open it with `nano ~/leftovers.sh`,
add what is missing to the end of the command, save, and run it again.

## Hint 1

You can already send error messages somewhere else than your screen. Sending them to a file would
only leave another file that nobody needs. Linux has a special place for output nobody wants.

## Hint 2

`/dev/null` looks like a file, but everything written to it is thrown away. Redirect the error
messages of the `find` command there. The normal output still goes into the mail.

## Hint 3

The second line of the script should become:

```sh
find /srv/photos -name '*.part' 2> /dev/null
```

Save with <kbd>Ctrl</kbd>+<kbd>O</kbd> and <kbd>Enter</kbd>, leave with <kbd>Ctrl</kbd>+<kbd>X</kbd>,
then run `./leftovers.sh`.

## Explanation

**`/dev/null`** is a device that swallows everything written to it. It never fills up, and reading it
gives nothing. Everybody may write to it, so it works in every command:

| Redirection | Effect |
|---|---|
| `2> /dev/null` | errors gone, results stay |
| `> /dev/null` | results gone, errors stay |

The second form is useful too. For a night job that should only be heard when something goes wrong,
`./nightly.sh > /dev/null` is exactly right.

Because the redirection is now part of the line in the script, it applies every time the script runs,
no matter who starts it. If you typed `./leftovers.sh 2> /dev/null` yourself, only that one run would
be quiet.

Throw errors away only when you know them. `find` reports every folder it can't open, and here that
is expected. But `2> /dev/null` hides *all* errors of that command. If somebody renames `/srv/photos`
one day, `find` will complain, nobody will see it, and the empty mail will look like good news.

A usual mistake is a forgotten slash. `dev/null` is an ordinary path in the current folder. Bash
answers `dev/null: No such file or directory` and doesn't start the command at all.
