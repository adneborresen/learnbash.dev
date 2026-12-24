---
id: skip-the-header
title: "Skip the header"
module: clean-export
concept: "Everything from a certain line onwards"
introduces: ["tail -n +"]
reuses: [tail, head, ">", "~"]
check: state
---

## Story

Every morning the shop exports the addresses for the day's parcels to `~/addresses.txt`. The label
printer makes one label per line, so the first label always reads `Name;Street;City`: the export
starts with a header line. Someone in the warehouse peels it off and throws it away.

The list has a different length every day.

## Goal

Save all the addresses to `~/labels.txt`, without the header line. Keep every address, in the same
order. Leave `~/addresses.txt` unchanged.

## Hint 1

`tail -n 5` prints the last five lines. With that you would have to count the addresses first,
every single day. You want to say "from the second line to the end" instead.

## Hint 2

`tail -n +NUMBER FILE`, with a plus sign, prints everything from line NUMBER onwards. The number
is the first line you want to see, not the number of lines to leave out.

## Hint 3

Run `tail -n +2 ~/addresses.txt > ~/labels.txt`. Then look at the beginning of the result with
`head -n 3 ~/labels.txt`: the first line should be Amara Okafor's address.

## Explanation

The plus sign changes what `tail` counts. Without it, the number is counted from the end of the
file. With it, the number is a line counted from the start:

| Command | Prints |
|---|---|
| `tail -n 2 addresses.txt` | the last two lines |
| `tail -n +2 addresses.txt` | line 2 and everything after it |
| `tail -n +1 addresses.txt` | the whole file |

So **`tail -n +2`** means "without the first line", however long the file is. The usual mistake is
`+1`, thinking of it as "skip one line". Nothing is skipped then: the output starts at line 1.

A header is useful for people and in the way for most tools. `sort` would move it somewhere
between the records, and `wc -l` would count it as one of them. That's why cleaning up a table
often starts with this step:

```sh
tail -n +2 ~/addresses.txt | sort
```

For the other end of a file, `head -n -1` prints everything except the last line. That one is a
GNU extra; `head` on a Mac doesn't know it.
