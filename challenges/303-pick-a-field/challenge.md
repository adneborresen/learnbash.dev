---
id: pick-a-field
title: "Keep the useful column"
module: clean-export
concept: "Picking one field from every line with cut"
introduces: [cut]
reuses: [head, ">", quoting, "~"]
check: state
---

## Story

Twenty-four parcels left the warehouse this morning. The courier's website can follow all of them
at once if you give it a file with one tracking number per line, and nothing else.

You have `~/shipments.txt`. On every line there are five fields, separated by `;`:

```
order;company;customer;tracking number;weight
```

This export has no header line. Private customers have no company, so that field is empty.

## Goal

Save the tracking number of every shipment to `~/tracking.txt`, one per line, in the same order.
Leave `~/shipments.txt` unchanged.

## Hint 1

You want the same field of every line. Number the fields from the left, starting with 1. An empty
field counts too: the separators around it are still there.

## Hint 2

`cut` keeps selected fields of every line. `-d` (delimiter) tells it which character separates the
fields, `-f` which field to keep: `cut -d ";" -f NUMBER FILE`. The quotes matter, because `;`
without quotes means "end of command" to Bash.

## Hint 3

Run `cut -d ";" -f 4 ~/shipments.txt > ~/tracking.txt`, then look at the first lines with
`head -n 3 ~/tracking.txt`.

## Explanation

**`cut`** takes the same piece out of every line. For a table with a separator you tell it two
things: the separator (`-d`) and the number of the field (`-f`).

```
$ cut -d ";" -f 1 shipments.txt | head -n 2
20411
20412
```

You can also ask for several fields:

| Option | Keeps |
|---|---|
| `-f 4` | field 4 |
| `-f 1,4` | fields 1 and 4, with the separator between them |
| `-f 3-5` | fields 3 to 5 |
| `-f 3-` | field 3 and everything after it |

`cut` always prints the fields in the order they have in the file, even if you write `-f 4,1`.

Three mistakes are common:

- **Forgetting the quotes.** In `cut -d ; -f 4`, Bash ends the command at the `;`. You get
  `cut: option requires an argument -- 'd'` and then `-f: command not found`.
- **Forgetting `-d`.** Then `cut` expects a tab between the fields. A line without any tab is
  printed whole, so it looks as if `cut` did nothing.
- **Counting only what you can see.** In `20411;;Priya Raman;…` the company is empty, but it is
  still field 2.

`cut` is happy with simple tables like this one. It doesn't know the rules of real CSV files, where
a value in double quotes may contain the separator.
