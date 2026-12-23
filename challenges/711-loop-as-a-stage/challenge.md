---
id: loop-as-a-stage
title: A loop in a pipeline
module: loops-functions
concept: "Redirecting or piping everything a loop prints"
introduces: ["done >"]
reuses: [for over files, "${ %}", ">", "|", "sort -nr", "$( )", wc, grep]
check: state
edit: [workload.sh]
---

## Story

Every colleague in customer service has a file with their questions in `~/tickets`, one question per
line. Some are `open`, some are `closed`. On Monday morning Babak wants to see who has how much on
their plate, so that he can share the work out. `~/workload.sh` counts for him, but `~/workload.txt`
always has just one line in it. It's about Zofia, who comes last in the alphabet.

## Goal

Change `~/workload.sh` so that `./workload.sh` writes one line for **every** file in `~/tickets` into
`~/workload.txt`:

- The line has the number of open questions, a space, and the name: `12 Ana Lima`
- The largest number is at the top. The order is numeric: 12 is above 9. Colleagues with the same
  number can come in any order, and those with 0 are in the list, too.
- Every run makes the list afresh. After two runs there is still one line for each colleague.

The two commands inside the loop count and print correctly. It's only about where their output goes.

## Hint 1

`>` empties the file each time it opens it. Inside the loop that happens in every round, so only the
last one is left. `>>` would collect the lines, but it also keeps those from last week, and it doesn't
sort. You need one place where all the lines of the loop come out together.

## Hint 2

From the outside, a whole loop is like one command. After `done` you can put what you would put after
any command: `> FILE` or `| COMMAND`. It then applies to everything that the loop prints, in all
rounds.

## Hint 3

Take `> ~/workload.txt` away from the `echo`. The last line of the loop becomes a pipeline:

```sh
done | sort -nr > ~/workload.txt
```

Run `./workload.sh` and look at the list with `cat ~/workload.txt`.

## Explanation

A loop is many commands on the inside, but **one command** from the outside. A redirection or a pipe
after **`done`** catches everything that all rounds print:

```sh
for file in *.txt; do
  …
  echo "$open ${file%.txt}"
done | sort -nr > ~/workload.txt
```

The loop prints its lines, `sort` waits for all of them and puts them in order, and the file is opened
once. Look at what the other places do:

| Where | Result |
|---|---|
| `echo … > list.txt` in the loop | Every round empties the file. Only the last line is left. |
| `echo … >> list.txt` in the loop | All lines, but the next run adds them again. |
| `done > list.txt` | All lines, in the order of the file names. |
| `done \| sort -nr > list.txt` | All lines, sorted. |

You already know two relatives: `done < FILE` gives a loop its input, and `{ …; } > FILE` collects the
output of several commands. `if … fi` can be followed by a redirection as well.

Sorting inside the loop doesn't help, because `sort` then gets a single line each time. And
`sort -nr list.txt > list.txt`, as a separate step afterwards, leaves an empty file: Bash empties it
before `sort` can read it.

There is one trap. The commands of a pipe run in separate shells, and so does the loop. A variable
that you change in there is unchanged afterwards:

```sh
count=0
cat list.txt | while read -r line; do count=$((count + 1)); done
echo "$count"     # 0
```

If you need the variable later, do without the pipe: `while …; do …; done < list.txt`.
