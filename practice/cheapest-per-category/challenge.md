---
id: cheapest-per-category
title: The cheapest of each
kind: drill
level: Hard
topics: [json, pipes]
check: state
---

## Task

The shop's API has answered with a list of all products, saved as `~/products.json`. The newsletter
wants to name the cheapest product of each category.

Write to `~/cheapest.tsv` one line per category: category, name and price, separated by tabs, sorted
by category. The price is written as in the API's answer:

```
lamps	Desk lamp	24.90
rugs	Small rug, blue	105.00
```

- Only products that are available count.
- A category without any available product is left out.
- No two available products of a category have the same price.
- Leave `~/products.json` unchanged.

## Hint 1

Look at one product first, and at how its price is written. Then there are two ways: let `jq` make
the groups and pick the smallest of each, or let it print a plain table and do the rest with tools
that work on lines.

## Hint 2

In `jq`, `map(select(…))` filters a list, `group_by(.category)` makes a list of groups, already
sorted, and `min_by(…)` picks the smallest of a list. The prices are text, and as text `10.50` comes
before `9.50`: `tonumber` turns text into a number.

## Explanation

```sh
jq -r '.products | map(select(.available)) | group_by(.category)[]
  | min_by(.price | tonumber) | [.category, .name, .price] | @tsv' ~/products.json > ~/cheapest.tsv
```

`group_by(.category)` turns the list into a list of lists, one for each category, sorted by its
name. `[]` hands them on one by one, so `min_by` sees one group at a time. A `|` inside the
parentheses belongs only to them: `min_by` compares by the number, but what comes out is still the
whole product with the price as it was.

The prices are strings, as in many APIs: `"9.50"`, with quotes. `min_by(.price)` would compare them
character by character. `1` comes before `9`, so `10.50` would win against `9.50`. The result looks
fine unless you know the prices.

The filter has to come before the grouping. If you take the cheapest first and then ask whether it
is available, the mugs disappear, although there are mugs to buy.

The other way uses `jq` only to make a table. `sort` puts the cheapest of each category on top of
its group, and `awk` keeps the first line of each:

```sh
jq -r '.products[] | select(.available) | [.category, .name, .price] | @tsv' ~/products.json |
  sort -t $'\t' -k 1,1 -k 3,3n | awk -F '\t' '!seen[$1]++'
```

`-t $'\t'` makes the tab the separator, so that names with spaces stay one field. `-k 1,1` sorts by
the category alone and `-k 3,3n`, within a category, by the price as a number.
