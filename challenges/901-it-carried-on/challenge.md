---
id: it-carried-on
title: It just carried on
module: robust-scripts
concept: "A script goes on after a failure, unless you stop it"
introduces: ["|| exit"]
reuses: ["$?", "||", exit, cd, rm, "*", "#!"]
check: state
edit: [clear-labels.sh]
---

## Story

Every evening `~/clear-labels.sh` empties the folder `~/label-queue`. It has done so for a year. On
Friday Kofi renamed that folder to `~/labels-to-print`. This morning Ines's list of suppliers, her
notes and the rota had vanished from her home folder, while the labels were all still there.

## Goal

The script contains only three commands. Find out how it could delete the wrong files, then change
it so that this can't happen again:

- **There is no folder `~/label-queue`**, like now: the script stops at once. It deletes nothing, it
  doesn't print `Label queue is empty.`, and its exit status is not 0. The error message from `cd` may
  appear.
- **The folder is there:** everything works as before. The `.txt` files in it are deleted, and the
  script prints `Label queue is empty.`

Leave the name of the folder in the script as it is. Whoever renamed it will put that right.

You can watch the accident happen: run `./clear-labels.sh`, then look around with `ls`. **Reset** brings
all files back.

## Hint 1

What does Bash do when a command in a script fails? It prints the message and goes on with the next
line. So ask yourself in which folder the script is when it gets to `rm *.txt`.

## Hint 2

You know both parts already. `||` runs a command only if the one before it failed, and `exit 1` ends
a script. Put together, they mean "do this, or stop here".

## Hint 3

Only the line with `cd` changes:

```sh
cd ~/label-queue || exit 1
```

Then run `./clear-labels.sh` and `echo $?`. There should be an error message and a 1, and with `ls`
you should still see all your files.

## Explanation

**A script doesn't stop when a command fails.** Bash runs one line after the other, and whether a line
worked makes no difference to the next one. At the prompt that is fine, because you read the error
message and think again. In a script nobody is reading.

This is what happened on Friday evening:

| Line | What it did |
|---|---|
| `cd ~/label-queue` | failed, so the script stayed in the folder it was started in: the home folder |
| `rm *.txt` | worked, but in the home folder |
| `echo "Label queue is empty."` | worked, too, so the script ended with status 0 |

**`|| exit 1`** at the end of a line means: if this fails, the script ends here, with a status that says
so. You need no message of your own when the command prints one, as `cd` does:

```
./clear-labels.sh: line 3: cd: /home/learner/label-queue: No such file or directory
```

If you want to say more, group a message with the `exit`:

```sh
cd ~/label-queue || { echo "Nothing deleted." >&2; exit 1; }
```

`cd ~/label-queue && rm *.txt` would have saved the files as well. But the `echo` on the next line would
still announce an empty queue.

Whenever later lines rely on an earlier one, ask what they would do without it. For `cd` the answer is
nearly always "something else, somewhere else". That's why many people never write `cd` in a script
without `|| exit 1`. ShellCheck, a program that looks for mistakes in scripts, asks for it, too.
