---
id: todo-list
title: A to-do list
module: projects
concept: "Project: one command with several jobs, and honest exit statuses"
introduces: []
reuses: ["$1", "$#", case, functions, "usage message", ">&2", exit, "[ ]", "[[ ]]", "(( ))", while read, wc, "sed addresses", ">>", quoted variables]
check: state
edit: [todo.sh]
other_ways:
  a-list-in-memory: "Reads the whole file into an array. Then the number of a task is just a place in the list."
---

## Story

The to-do list of the office was a row of sticky notes on Sachiko's screen. On Tuesday, three of them came
off and fell behind the radiator, and with them the order for packing tape. From now on the list is a file,
`~/todo.txt`, with one task per line. What is missing is a handy command for it.

## Goal

Write `~/todo.sh` with three jobs. The first argument says which one it is:

| Command | What it does | It prints |
|---|---|---|
| `./todo.sh add "Buy stamps"` | adds the task at the end of the list | `Added: Buy stamps` |
| `./todo.sh list` | shows all tasks, with their numbers | `1. Order packing tape`, and so on |
| `./todo.sh done 2` | deletes the second task from the list | `Done: Call the plumber` |

After `done 2`, the third task is number 2, the fourth is number 3, and so on.

- **The text stays exactly as it was typed**, with every space, `\`, `*` and `&`.
- **If there are no tasks,** `list` prints `Nothing to do`. That's also right if there is no `~/todo.txt` yet.
- **If no task has this number,** as with `done 99`, `done 0`, `done two` or `done 1,3`, there is a message on
  the error output and the exit status is 1.
- **If the command itself is wrong,** the line `Usage: ./todo.sh add TEXT | list | done NUMBER` appears on the
  error output and the exit status is 2. That is so if there is no job, an unknown one, or if a job gets too
  few or too many arguments. An empty text doesn't count as a task, so `add ""` is wrong as well.
- **If anything goes wrong,** nothing is printed on the normal output, and `~/todo.txt` stays as it is.
  Otherwise the exit status is 0.

There are a few tasks in `~/todo.txt` to try it with. The check brings lists of its own.

## Hint 1

Start with the frame: a `case` that looks at the first argument and has one branch for each job, plus one for
everything else. Fill in `list` first. With it, you can see what the others do.

## Hint 2

`done` is the difficult one. Before anything is deleted, the number has to pass some questions: Does it consist
of digits only? Is it at least 1? Is it at most the number of lines in the file? After that, deleting line
`$2` is a job for `sed`, which can also print a single line. Get the text of the task before you delete it.

For the usage line, a function is practical, because you need it in several places.

## Hint 3

The frame could look like this:

```sh
file=~/todo.txt
usage() { …; exit 2; }

case ${1-} in
  add)
    [ $# -eq 2 ] && [ -n "$2" ] || usage
    …
    ;;
  list) … ;;
  done) … ;;
  *) usage ;;
esac
```

`sed -n "${2}p"` prints one line of a file, and `sed -i "${2}d"` deletes it. Then try to break it: `done 1,3`,
`done ""`, a list with the same task twice, and a file that doesn't exist.

## Explanation

Many big commands are built like this one: `git add`, `docker run`, `apt install`. The first argument chooses
the job, and `case` leads to the lines that do it.

The interesting part is `done`:

```sh
if ! [[ $2 =~ ^[1-9][0-9]*$ ]] || (( $2 > count )); then
  echo "There is no task number $2." >&2
  exit 1
fi
task=$(sed -n "${2}p" "$file")
sed -i "${2}d" "$file"
```

`=~` compares with a pattern as `grep -E` knows it: a digit from 1 to 9, then any number of digits. A `case` or
`grep -q` would do as well. `count` is the number of lines in the file, or 0 if there is no file.

Without the questions at the beginning, `sed` gets whatever somebody typed, and it takes it for a command:

| Typed | `sed` gets | What happens |
|---|---|---|
| `done 1,3` | `1,3d` | three tasks are gone |
| `done ""` | `d` | **all** tasks are gone |
| `done '$'` | `$d` | the last task is gone |
| `done 99` | `99d` | nothing, and the script says `Done:` all the same |

It's the same with every tool that has a language of its own. Check a value **before** you build a command from
it.

Three more places where such a list goes wrong quietly:

- **Looking for the text instead of the number.** `grep -v "$task"` deletes every task with that text in it. If
  "Order tape" is on the list twice, both are gone.
- **`echo $2` without quotes.** Several spaces become one, and a `*` turns into the names of your files. Even with
  quotes, `echo` keeps a task called `-n` to itself. `printf '%s\n' "$2"` prints everything.
- **`read` without `-r`** eats the backslashes of `C:\labels`.

The two statuses for failure tell a script that uses yours what went wrong: 1 means "I understood you, but it
didn't work", 2 means "I didn't understand you". That's why the messages belong on the error output. A script
that saves the output of `list` doesn't want to find a complaint in it.

By the way, `done` is one of Bash's own words. After `case … in` that is no problem, but you couldn't call a
function `done`.

One case is still open. If two people add a task at the same moment, both are saved, because `>>` always writes at
the end. But if one adds while the other deletes, a task can get lost. `flock` would help, as in part 9.
