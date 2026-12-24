---
title: jq
description: Reads JSON - shows it neatly, picks out values, filters lists and builds new JSON.
category: Data and calculation
keywords: [parse json, read json, format json, pretty print json, json in bash, extract value from json, json to csv]
usage: jq [OPTION]... 'FILTER' [FILE]...
options:
  - flags: ["-r", "--raw-output"]
    text: Print text without the quotes around it.
  - flags: ["-c", "--compact-output"]
    text: Print each result on a single line.
  - flags: ["-e", "--exit-status"]
    text: Fail (exit status 1) if the last result is null or false.
  - flags: ["-n", "--null-input"]
    text: Read no input, to build new JSON from nothing.
  - flags: ["-s", "--slurp"]
    text: Read all input into one list first.
  - flags: ["-R", "--raw-input"]
    text: Take each line of the input as text, not as JSON.
  - flags: ["-S", "--sort-keys"]
    text: Print the fields of every object in alphabetical order.
  - flags: ["-j", "--join-output"]
    text: Like -r, but without a new line after each result.
  - flags: ["--arg"]
    arg: NAME VALUE
    text: Give the filter a variable $NAME with this text.
  - flags: ["--argjson"]
    arg: NAME JSON
    text: Give the filter a variable $NAME with this JSON value, such as a number.
  - flags: ["--slurpfile"]
    arg: NAME FILE
    text: Give the filter a variable $NAME with the contents of a JSON file, as a list.
  - flags: ["--rawfile"]
    arg: NAME FILE
    text: Give the filter a variable $NAME with the text of a file.
  - flags: ["--tab"]
    text: Indent with tabs instead of two spaces.
  - flags: ["--indent"]
    arg: NUM
    text: Indent with this many spaces (at most 7).
  - flags: ["-C", "--color-output"]
    text: Use colours even when the output goes into a pipe or a file.
  - flags: ["-M", "--monochrome-output"]
    text: Don't use colours.
  - flags: ["-f", "--from-file"]
    text: Read the filter from a file instead of the command line.
related: [commands/curl, guides/jq-step-by-step, guides/read-csv-and-json, commands/awk, commands/column]
exercises: [read-the-json, pick-from-the-json, cheapest-per-category, orders-from-json]
setup: |
  printf '%s' '{"id":1007,"customer":{"name":"Ada Olsen","city":"Bergen"},' \
    '"paid":true,"items":[{"sku":"lamp","qty":2,"price":24.9},' \
    '{"sku":"desk","qty":1,"price":180}]}' > order.json
  cat > products.json <<'XSETUPX'
  [
    { "name": "Desk lamp", "price": 24.9, "stock": 3, "tags": ["light", "desk"] },
    { "name": "Oak desk", "price": 180, "stock": 0, "tags": [] },
    { "name": "Chair", "price": 45.5, "stock": 12, "tags": ["seat"] }
  ]
  XSETUPX
---

## Make JSON readable

A dot is the filter that changes nothing. `jq` prints the whole document, indented:

```run
jq . order.json
```

```output
{
  "id": 1007,
  "customer": {
    "name": "Ada Olsen",
    "city": "Bergen"
  },
  "paid": true,
  "items": [
    {
      "sku": "lamp",
      "qty": 2,
      "price": 24.9
    },
    {
      "sku": "desk",
      "qty": 1,
      "price": 180
    }
  ]
}
```

It works just as well behind a pipe: `curl -s https://api.example.com/orders/1007 | jq .`

Many systems come without `jq`. On Debian and Ubuntu, `sudo apt install jq` adds it.

## Pick out a value

Write the path to it, with dots. `-r` leaves out the quotes around text, which is what you want in a
script:

```run
jq .customer.name order.json
jq -r .customer.name order.json
```

```output
"Ada Olsen"
Ada Olsen
```

A field that doesn't exist gives `null`, not an error. Names with a dash or a space need quotes:
`jq '."first-name"'`.

## Lists

`.items[0]` is the first entry, `.items[-1]` the last, and `.items[:10]` a list of the first ten.
`.items[]` gives every entry, one after the other. From there the path goes on:

```run
jq -r '.items[0].sku' order.json
jq -r '.items[].sku' order.json
jq '.items | length' order.json
```

```output
lamp
lamp
desk
2
```

The `|` inside the quotes is `jq`'s own pipe: it hands the result on the left to the filter on the
right. Always put filters in single quotes, because `[ ] | ( ) $` mean something to the shell.

## What is in there?

`keys` lists the names of the fields. `to_entries` turns an object into a list of names and values, for
when you don't know the names:

```run
jq -c keys order.json
jq -r '.customer | to_entries[] | "\(.key): \(.value)"' order.json
```

```output
["customer","id","items","paid"]
name: Ada Olsen
city: Bergen
```

## Only the entries that match

`select` keeps an entry if the condition is true. This file is a list, so the path starts with `.[]`:

```run
jq -r '.[] | select(.stock < 5) | .name' products.json
```

```output
Desk lamp
Oak desk
```

| Condition | Meaning |
|---|---|
| `.name == "Chair"` | exactly this text |
| `.stock > 0 and .price < 50` | both; there is also `or` |
| `.stock > 0 \| not` | the opposite |
| `.name \| test("desk"; "i")` | matches a regular expression, `i` ignores case |
| `.name \| startswith("Oak")` | starts with this text |
| `.tags \| index("light")` | the list contains this entry |
| `has("sale")` | there is a field with this name |

## Several values on a line

`"\( )"` puts values into a text:

```run
jq -r '.[] | "\(.name): \(.stock) in stock"' products.json
```

```output
Desk lamp: 3 in stock
Oak desk: 0 in stock
Chair: 12 in stock
```

For a table, collect the values in a list and turn it into CSV with `@csv`, or into columns separated
by tabs with `@tsv`:

```run
jq -r '.[] | [.name, .price, .stock] | @csv' products.json
```

```output
"Desk lamp",24.9,3
"Oak desk",180,0
"Chair",45.5,12
```

## Calculate, sort and group

`map( )` does something with every entry of a list and gives a list again. `add` adds up a list:

```run
jq '.items | map(.qty * .price) | add' order.json
jq -r 'sort_by(.price) | reverse | .[0].name' products.json
jq -c 'map({name, sold_out: (.stock == 0)})' products.json
```

```output
229.8
Oak desk
[{"name":"Desk lamp","sold_out":false},{"name":"Oak desk","sold_out":true},{"name":"Chair","sold_out":false}]
```

`{name, …}` builds a new object; `name` alone is short for `name: .name`. There are also `min_by( )`,
`max_by( )`, `unique_by( )` and `group_by( )`:

```sh
# How many orders per city
jq -r 'group_by(.city)[] | "\(.[0].city) \(length)"' orders.json
```

## Use a shell variable

Hand it over with `--arg`. Inside the filter it's called `$name`:

```run
wanted='Oak desk'
jq --arg name "$wanted" '.[] | select(.name == $name) | .price' products.json
```

```output
180
```

`--arg` always gives text. For numbers use `--argjson max 50`. For `jq`, a number never equals a text, and
is smaller than any text.

## Build JSON

Never glue JSON together with `echo`: one quote in a name, and it's broken. `jq -n` does the quoting:

```run
jq -nc --arg name 'Ada "Al" Olsen' --argjson qty 3 '{name: $name, qty: $qty}'
```

```output
{"name":"Ada \"Al\" Olsen","qty":3}
```

## Change a file

Assign a new value, or remove a field with `del( )`. The result is printed; the file stays as it was:

```run
jq -c '.paid = false | .customer.city = "Oslo" | del(.items)' order.json
```

```output
{"id":1007,"customer":{"name":"Ada Olsen","city":"Oslo"},"paid":false}
```

`jq` has no option to change a file in place. Write to a new file, and replace the old one only if
that worked:

```sh
jq '.paid = false' order.json > order.new && mv order.new order.json
```

More to copy:

```sh
# Change one entry of a list
jq 'map(if .name == "Chair" then .stock = 20 else . end)' products.json
# Remove entries from a list
jq 'map(select(.stock > 0))' products.json
# All different values of a field
jq -r 'map(.city) | unique | .[]' orders.json
# Put two objects together; where both have a field, the second wins
jq -s '.[0] * .[1]' defaults.json settings.json
# Turn lines of text into a list
jq -Rn '[inputs]' names.txt
```

## In scripts

Read several values at once, separated by tabs:

```run
jq -r '.items[] | [.sku, .qty] | @tsv' order.json |
  while IFS=$'\t' read -r sku qty; do
    echo "pack $qty x $sku"
  done
```

```output
pack 2 x lamp
pack 1 x desk
```

Tabs in a row count as one for `read`, so an empty value would let the next ones move up.

`//` gives a value to use instead of `null` (and of `false`), and `-e` makes `jq` fail when there is none:

```run
jq -r '.coupon // "no coupon"' order.json
jq -e .coupon order.json > /dev/null || echo "there is no coupon"
```

```output
no coupon
there is no coupon
```

## Usual mistakes

- **`parse error: Invalid numeric literal`**: the input isn't JSON. Often it's an error page in HTML.
  Look at it without `jq`.
- **`Cannot index array with string`**: it's a list, not a single object. Write `.[].name`.
- **`Cannot iterate over null`**: the path before `[]` doesn't exist. Check the spelling, or write `[]?` to
  ignore it.
- **`desk/0 is not defined`**: text inside a filter needs double quotes, as in `select(.name == "desk")`.
- **`=` instead of `==`** in `select` assigns instead of comparing, and every entry passes.
- **`jq … file > file` leaves an empty file.** The shell empties it before `jq` reads it.
