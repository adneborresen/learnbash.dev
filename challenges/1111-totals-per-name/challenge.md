---
id: totals-per-name
title: Totals per name
module: regex-sed-awk
concept: "One total for each name: arrays in awk"
introduces: [awk arrays]
reuses: [awk, END, sort, "|", ">", quoting]
check: state
other_ways:
  array-in-bash: 'The same idea with an array in Bash. It is longer, and much slower for a large file, but useful when a script goes on working with the totals.'
---

## Story

Coffee in the shop's kitchen costs 30 cents a cup, and there is no till, only a list beside the machine.
When you take coffee, you write down the day, your name and the number of cups. At the end of the month
Kaito collects the money. In November the list has 92 lines, and he doesn't feel like adding them up by
hand:

```
Mon 02  Stijn    3
Mon 02  Johan    3
```

## Goal

Save to `~/cups.txt` how many cups each person had in November, according to `~/coffee.txt`:

- one line for each person: the name, a space, the **total number of cups**
- in alphabetical order of the names

In another month it might have begun like this:

```
Alice 14
Bruno 9
```

Leave `~/coffee.txt` as it is.

## Hint 1

With one running total you get the cups of the whole team. You could go through the file again for each
person, but there is a better way: keep a separate total for every name that turns up, all at the same
time.

## Hint 2

In `awk`, a variable can have many compartments, each with a label of its own: `cups["Bruno"]`,
`cups["Alice"]`. The label may come from the line, so `cups[$3] += $4` adds to the compartment of the
person on that line.

At the end, a loop goes through all the labels: `for (name in cups)`. It takes them in no particular order,
so sort the result.

## Hint 3

The last piece is what to print for each name: the label, and what is in its compartment.

```sh
awk '{ cups[$3] += $4 } END { for (name in cups) print ... }' ~/coffee.txt | sort > ~/cups.txt
```

## Explanation

An **array** in `awk` stores values under labels, like `declare -A` in Bash. You don't have to announce it. A
compartment is created when you first use it, and it starts out empty, which counts as 0.

This is how `{ cups[$3] += $4 }` works its way through three lines:

| Line | What happens | `cups` afterwards |
|---|---|---|
| `Mon 02  Mei  2` | a new compartment for `Mei` | Mei: 2 |
| `Mon 02  Jo   1` | another one for `Jo` | Mei: 2, Jo: 1 |
| `Tue 03  Mei  3` | 3 more for `Mei` | Mei: 5, Jo: 1 |

One pass through the file is enough, whether there are 8 names or 8,000. And nobody has to know the names
beforehand.

`for (name in cups)` puts one **label** after the other into `name`. The value belonging to it is
`cups[name]`. The order isn't fixed: it's neither the order in the file nor the alphabet, and another version
of `awk` may choose a different one. That's why `sort` comes after it. With `sort -k 2 -nr`, whoever drinks
the most comes first.

The usual mistakes:

- **Without the `[$3]`**, there is only one compartment for all, and you get the total of the whole team.
- **`cups[$3]++`** adds 1 for each line, so it counts how often somebody wrote something down. Here, some
  took two or three cups at once.
- **`cups["$3"]`** has only one compartment, with the label `$3`. In double quotes, it's just text.

Counting with `++` is useful, too. This prints how often each word appears in the first column of a file,
without having to sort it before, as you would for `uniq -c`:

```sh
awk '{ n[$1]++ } END { for (word in n) print n[word], word }' FILE
```
