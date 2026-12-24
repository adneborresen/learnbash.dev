---
id: in-the-background
title: In the background
module: processes
concept: "Starting a command without waiting for it"
introduces: ["&", jobs]
reuses: [">", "./", kill]
check: state
---

## Story

Before the new collection goes online, `~/previews.sh` has to make 900 small preview pictures. That takes
an hour. Meanwhile you have other things to do in this terminal, and at noon Sunita takes your place. She
needs to see what is still running here.

## Goal

Run `./previews.sh` first and watch it for a moment: as long as it works, you have no prompt. Stop it with
<kbd>Ctrl</kbd>+<kbd>C</kbd>. Then do it better, so that in the end both of these are true:

- `~/previews.sh` is running once, **in the background**, and what it prints goes into `~/previews.log`
  instead of onto your screen.
- `~/running.txt` contains the list of the background jobs of this shell, saved while `previews.sh` was
  running.

Don't wait for the previews to be finished. They should still be in the making when you press Check.

## Hint 1

The shell normally waits until a command has finished before it shows the next prompt. One single
character at the very end of the command line tells it not to wait.

## Hint 2

That character is `&`. The redirection you know, `> previews.log`, goes before it. Afterwards, `jobs`
prints what this shell has running in the background. You can save its output like that of any other
command.

## Hint 3

```sh
./previews.sh > ~/previews.log &
jobs
jobs > ~/running.txt
```

## Explanation

With **`&`** at the end, the shell starts the command and gives you the next prompt at once. Both now run
at the same time. The shell answers with two numbers:

```
[1] 2345
```

`1` is the **job number** in this shell, `2345` the process ID. **`jobs`** lists the jobs:

```
[1]+  Running                 ./previews.sh > ~/previews.log &
```

You can use either number to stop it: `kill %1` or `kill 2345`. The `%` means "job number". Without it,
`kill 1` would be meant for process 1, the first one of the whole machine.

When a job ends, the shell tells you with `Done`, just before one of the next prompts.

| | in front | in the background |
|---|---|---|
| Start | `./previews.sh` | `./previews.sh &` |
| Prompt | when it has finished | at once |
| Stop | <kbd>Ctrl</kbd>+<kbd>C</kbd> | `kill %1` |
| Output | on the screen | also on the screen, unless you redirect it |

The last line is the usual surprise. A command in the background still prints to your terminal, in the
middle of what you are typing. That looks worse than it is, since your text isn't changed by it, but it
is hard to read. So send the output to a file. For the error messages as well, write
`> previews.log 2>&1 &`.

Two more things to know:

- `jobs` only knows what was started in **this** shell. For everything else there are `ps` and `pgrep`.
- `&` and `&&` look alike and have nothing in common. `&&` waits for the first command and looks at its
  exit status; `&` doesn't wait at all.
