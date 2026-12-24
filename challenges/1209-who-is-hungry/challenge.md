---
id: who-is-hungry
title: Who is hungry?
module: processes
concept: "Finding the process that uses the most processor time"
introduces: [top]
reuses: [ps, head, "|"]
check: answer
answer_label: "Name of the program"
expected_answer: "price-import"
---

## Story

The shop's computer has been slow all morning, and the till takes seconds to open. Oyelaran blames the
search, `search-index`, because it is by far the largest program on the machine. He wants to switch it off.
Chiara isn't so sure. Being large is one thing, keeping the processor busy is another.

## Goal

Find out which program uses the most **processor time** at the moment, and enter its name.

The tool you use to look needs some processor time itself, so don't be surprised to find it near the top.
It isn't the culprit.

## Hint 1

You know the list of all processes. Two of its columns show what each one consumes, `%CPU` for the
processor and `%MEM` for the memory. You need the list in the right order, or a tool that always keeps the
busiest at the top.

## Hint 2

There are two ways:

- `top` shows the processes that use the most processor time, and refreshes the list every few seconds.
  Press <kbd>q</kbd> to leave it.
- `ps aux --sort=-%cpu` prints the usual list once, sorted by that column. The minus puts the largest
  first. You only need its beginning.

On a narrow screen, `top` cuts long names off and puts a `+` at the end, or has no room for the names at
all. `ps` with `head` behind it shows them in full.

## Hint 3

Run `ps aux --sort=-%cpu | head`. Skip the lines of `ps`, `head` and `bash`, which are your
own, and the names in square brackets, which are parts of Linux. What is left at the top is a program from
`/opt/shop`. Enter its name without the folder.

## Explanation

A computer gets slow when something keeps the **processor** busy, or when the **memory** runs out. These
are different questions, and the answers are often different programs. `search-index` holds the most
memory here, but it does nothing with it at the moment. `price-import` is small and calculates almost
without a break.

**`top`** is the tool for a first look at a slow machine:

| Key | Effect |
|---|---|
| <kbd>P</kbd> | sort by processor time (that's how it starts) |
| <kbd>M</kbd> | sort by memory |
| <kbd>q</kbd> | leave |

Capital letters matter here. Above the list, `load average` says how many processes wanted the processor
(or waited for the disk) at the same time, on average over the last 1, 5 and 15 minutes. If that is far
above the number of processors for a while, there is a queue.

`ps` can sort as well: `--sort=-%cpu` or `--sort=-%mem`. Its output can be saved, filtered, and used in a
script. But the two don't measure the same:

| | `%CPU` means |
|---|---|
| `top` | the share since the last refresh, so what is going on **now** |
| `ps` | the average since the process was started |

A program that has slept for a week and went wild a minute ago looks harmless in `ps`. The other way
round, `ps` shows a program that has only just started with a large number, like `ps` itself. If you
are in doubt, trust `top`.

Before you stop anything, remember that some program is always at the top of the list. Watch it for a while.
Is it busy all the time? And is that unusual for this program? An import may keep the processor busy for ten
minutes and be fine. If it has done so since yesterday, something is wrong.
