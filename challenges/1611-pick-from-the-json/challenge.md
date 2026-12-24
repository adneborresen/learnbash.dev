---
id: pick-from-the-json
title: Pick from the JSON
module: servers
concept: "Keeping only the entries of a JSON list that match a condition"
introduces: ["jq select"]
reuses: [jq, ">", quoting]
check: state
---

## Story

Every return is checked by hand, and most of them are paid back the same day. Giulia only has to approve
those that are worth **more than 100 euros**. The returns of this week are in `~/returns.json`: a list
with 16 entries, each with the customer, the product, its value and the reason.

Last week somebody picked them out by eye. He overlooked one, and asked Giulia about a teapot for 95
euros.

## Goal

Write the names of the customers whose return is worth more than 100 euros to `~/to-approve.txt`. One
name per line, without quotes, in any order.

A return for exactly 100 euros doesn't need Giulia. Leave `~/returns.json` as it is.

Have a look at the first entries with `jq . ~/returns.json | head -n 20`. The file doesn't begin with
`{`, but with `[`. It is a list, and `jq` has to take it apart before it can look at a single entry.

## Hint 1

Do it in three steps, and look at the result after each: take the list apart, keep the entries with a
high value, then take the name out of each of those. `jq` has its own pipe between such steps.

## Hint 2

- `.[]` takes a list apart: it gives one entry after the other.
- `select(…)` lets an entry through if the condition in the brackets is true, such as
  `select(.value > 500)`.
- `|` hands the results of one step to the next, inside the filter. Put the whole filter in single
  quotes, or your shell takes the `|` and the `>` for itself.

## Hint 3

The names alone come from `jq -r '.[] | .customer' ~/returns.json`. Now put the condition in between:

```sh
jq -r '.[] | select(.value > 100) | .customer' ~/returns.json
```

Send the output to `~/to-approve.txt` when it looks right.

## Explanation

The filter is a pipeline of its own, and it runs inside `jq`:

```
.[]                       16 entries, one after the other
select(.value > 100)      those for which the condition is true, whole and unchanged
.customer                 the name from each of them
```

`select` works like `grep`: it lets something through or it doesn't. But `grep` looks at lines, and a
return takes up seven lines here. `grep` can find the line with the value, but the name is on another
one. `select` looks at an entry as a whole, no matter how it is spread over the lines.

| Condition | True for |
|---|---|
| `.value > 100`, `>=`, `<`, `<=` | numbers |
| `.reason == "damaged"` | exactly this text |
| `.reason != "damaged"` | everything else |
| `.value > 100 and .reason == "damaged"` | both; there is also `or` |
| `.product \| test("lamp")` | texts that match a pattern |

Three things go wrong again and again:

- **`=` instead of `==`.** One sign alone sets a value, two compare. `select(.reason = "damaged")` lets
  everything through.
- **A number in quotes.** For `jq`, `100` is a number and `"100"` is a text, and a number is never more
  than a text. `select(.value > "100")` finds nothing, without any error.
- **Double quotes around the filter.** Texts in a filter need double quotes, so the outside takes single
  ones: `'.[] | select(.reason == "damaged")'`.

A value from the shell doesn't get into single quotes. Hand it over with `--argjson` for a number, or
`--arg` for a text:

```sh
jq -r --argjson limit "$1" '.[] | select(.value > $limit) | .customer' returns.json
```

If the list isn't at the top but inside, begin with its name: `.returns[]`. And to print several values
on one line, build a text with `\( )`: `"\(.customer): \(.value)"`.
