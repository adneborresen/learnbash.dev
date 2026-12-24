---
title: jq, step by step
description: "Learn jq on one small file: paths, lists, select, missing values, new objects, sums per group, dates, changing a file, and a program in a file."
category: Understand the shell
keywords: [jq tutorial, learn jq, jq for beginners, jq examples, jq select, jq group_by, jq map, jq loop bash, json command line, edit json file, jq null, jq script]
related: [commands/jq, guides/use-a-web-api, guides/read-csv-and-json, errors/cannot-iterate-over-null, guides/awk-step-by-step]
exercises: [read-the-json, pick-from-the-json, cheapest-per-category, orders-from-json]
setup: |
  cat > orders.json <<'XSETUPX'
  {"shop": "Harbour", "open": 4, "orders": [
    {"id": 1041, "at": "2026-06-01T08:12:00Z", "paid": true,
     "customer": {"name": "Ada Olsen", "city": "Bergen"},
     "items": [{"sku": "lamp", "qty": 2, "price": 24.5},
               {"sku": "desk", "qty": 1, "price": 180}]},
    {"id": 1042, "at": "2026-06-01T15:40:00Z", "paid": false,
     "customer": {"name": "Ben Dahl", "city": "Oslo"},
     "items": [{"sku": "chair", "qty": "4", "price": 45}],
     "note": "ring twice"},
    {"id": 1043, "at": "2026-06-02T09:05:00Z", "paid": true,
     "customer": {"name": "Cleo \"CJ\" Berg", "city": null},
     "items": []},
    {"id": 1044, "at": "2026-06-03T11:30:00Z", "paid": true,
     "customer": {"name": "Dev Rao", "city": "Bergen"},
     "items": [{"sku": "lamp", "qty": 1, "price": 24.5}], "note": null}
  ]}
  XSETUPX
---

`jq` reads JSON, takes out what you ask for, and can turn it into something else. The [jq page](/commands/jq/) is for
looking things up. This guide starts at the beginning and ends with a finished report, always on the same file: four
orders, as the server of a shop sends them. (On Debian and Ubuntu, `sudo apt install jq` adds `jq` where it's missing.)

```run
cat orders.json
```

```output
{"shop": "Harbour", "open": 4, "orders": [
  {"id": 1041, "at": "2026-06-01T08:12:00Z", "paid": true,
   "customer": {"name": "Ada Olsen", "city": "Bergen"},
   "items": [{"sku": "lamp", "qty": 2, "price": 24.5},
             {"sku": "desk", "qty": 1, "price": 180}]},
  {"id": 1042, "at": "2026-06-01T15:40:00Z", "paid": false,
   "customer": {"name": "Ben Dahl", "city": "Oslo"},
   "items": [{"sku": "chair", "qty": "4", "price": 45}],
   "note": "ring twice"},
  {"id": 1043, "at": "2026-06-02T09:05:00Z", "paid": true,
   "customer": {"name": "Cleo \"CJ\" Berg", "city": null},
   "items": []},
  {"id": 1044, "at": "2026-06-03T11:30:00Z", "paid": true,
   "customer": {"name": "Dev Rao", "city": "Bergen"},
   "items": [{"sku": "lamp", "qty": 1, "price": 24.5}], "note": null}
]}
```

**JSON in a minute.** There are only two ways to put values together:

- An **object** in braces: names with values, such as `"id": 1041`. The names have double quotes, and their order means
  nothing.
- A **list** in square brackets: values one after another, in a fixed order. It's also called an array.

A value is a text in double quotes, a number, `true`, `false`, `null` for "nothing", or again an object or a list.
Spaces and line breaks between the parts are only there for people.

The file has a few traps in it, as real answers do. One `qty` is in quotes. Cleo's city is `null`, and she has ordered
nothing. `note` is sometimes there and sometimes not.

## 1. Make it readable

Servers mostly send everything on a single line. The filter `.` stands for "all of it", and `jq` prints it with one
value on each line:

```run
jq . orders.json | head -n 12
```

```output
{
  "shop": "Harbour",
  "open": 4,
  "orders": [
    {
      "id": 1041,
      "at": "2026-06-01T08:12:00Z",
      "paid": true,
      "customer": {
        "name": "Ada Olsen",
        "city": "Bergen"
      },
```

If the file isn't valid JSON, `jq` says so here, with the line where it noticed. `-c` does the opposite and prints
everything on one line.

## 2. Follow a path

A dot and a name go one step into an object. A number in brackets takes one entry of a list. It starts at 0, and `-1` is
the last one:

```run
jq '.shop' orders.json
jq '.orders[0].customer.name' orders.json
jq '.orders[-1].id' orders.json
```

```output
"Harbour"
"Ada Olsen"
1044
```

The text in single quotes is the filter. The quotes keep the shell away from it. The answers are JSON again, so texts
have their double quotes. In a script you want the text alone. That's `-r`:

```run
jq -r '.orders[2].customer.name' orders.json
```

```output
Cleo "CJ" Berg
```

A name with a dash or a space needs quotes: `."first-name"`.

## 3. Every entry of a list

Empty brackets take the list apart. What comes after them is done **for every entry**. There's no loop to write:

```run
jq '.orders[].id' orders.json
```

```output
1041
1042
1043
1044
```

`jq` has a pipe of its own. It hands every value on the left to the filter on the right. There, `.` is that value. A
comma gives several results:

```run
jq '.orders[] | .id, .customer.city' orders.json
```

```output
1041
"Bergen"
1042
"Oslo"
1043
null
1044
"Bergen"
```

## 4. What is in there?

With data you don't know, ask for the names and the number of entries before you write a path:

```run
jq -c 'keys' orders.json
jq '.orders | length' orders.json
```

```output
["open","orders","shop"]
4
```

The first entry of a list isn't always like the others. This collects the names from all four, and the kinds of value
that `qty` can have:

```run
jq -c '[.orders[] | keys[]] | unique' orders.json
jq -c '[.orders[].items[].qty | type] | unique' orders.json
```

```output
["at","customer","id","items","note","paid"]
["number","string"]
```

Square brackets around a filter collect everything it gives in one list. `unique` sorts that list and leaves out what is
there twice. A `qty` that is a text now and then would have been a surprise later on.

## 5. Only some entries

`select` lets a value through if the condition is true:

```run
jq '.orders[] | select(.paid and .customer.city == "Bergen") | .id' \
  orders.json
jq '.orders[] | select(.customer.name | test("berg"; "i")) | .id' orders.json
```

```output
1041
1044
1043
```

Text inside a filter always has double quotes. `test` looks for a [regular
expression](/guides/wildcards-and-regular-expressions/), and `"i"` ignores upper and lower case.

| Condition | True for |
|---|---|
| `.id != 1042` | all but this one |
| `.id > 1041 and .id < 1044` | both; there's also `or` |
| `.paid \| not` | orders that aren't paid |
| `.customer.city == null` | orders without a city |
| `any(.items[]; .sku == "lamp")` | orders with a lamp among the items |
| `(.customer.name \| test("^A")) and .paid` | paid orders of customers whose name begins with A; the part with the pipe needs its parentheses |

`==` compares, one `=` changes. `select(.id = 1042)` lets every order through.

## 6. Nothing there: null

A field that doesn't exist gives `null`, the same as one that has the value `null`. That's not an error:

```run
jq '.orders[].note' orders.json
```

```output
null
"ring twice"
null
null
```

A spelling mistake looks just like that. `has("note")` tells you whether the field is there at all.

`//` says what to take instead:

```run
jq -r '.orders[] | .customer.city // "unknown"' orders.json
```

```output
Bergen
Oslo
unknown
Bergen
```

It also replaces `false`, so `.paid // "unknown"` would hide the order that isn't paid.

The error comes one step later, when something is done with the `null`. Taking it apart is the classic:

```run
jq '.orders[].note[]' orders.json
```

```output
jq: error (at orders.json:16): Cannot iterate over null (null)
```

[Cannot iterate over null](/errors/cannot-iterate-over-null/) shows how to find the reason. A `?` behind a filter keeps
such errors quiet, and there's no result for that entry. Together with `//`, it gives you a value in every case:
`(.qty | tonumber?) // 0`.

## 7. Put values into a text

`\( )` inside double quotes is filled in, and there can be a whole filter in it:

```run
jq -r '.orders[] | "\(.id) \(.customer.name): \(.items | length)"' \
  orders.json
```

```output
1041 Ada Olsen: 2
1042 Ben Dahl: 1
1043 Cleo "CJ" Berg: 0
1044 Dev Rao: 1
```

`join` makes one text of a list, with something in between:

```run
jq -r '.orders[0] | "\(.id): \([.items[].sku] | join(", "))"' orders.json
```

```output
1041: lamp, desk
```

For a table, put the values into a list, and hand it to `@csv` or `@tsv`:

```run
jq -r '.orders[] | [.id, .customer.name, .customer.city] | @csv' orders.json
```

```output
1041,"Ada Olsen","Bergen"
1042,"Ben Dahl","Oslo"
1043,"Cleo ""CJ"" Berg",
1044,"Dev Rao","Bergen"
```

`@csv` takes care of the quotes inside a name, as a spreadsheet expects it. `@tsv` puts tabs between the values. Both
need `-r`. Otherwise the line is printed as a JSON text, with quotes around it and a backslash before each one inside.

## 8. Build something new

Write the result as it should look, with filters in place of the values:

```run
jq -c '.orders[] | {id, city: .customer.city}' orders.json
jq -c '[.orders[].customer.name]' orders.json
```

```output
{"id":1041,"city":"Bergen"}
{"id":1042,"city":"Oslo"}
{"id":1043,"city":null}
{"id":1044,"city":"Bergen"}
["Ada Olsen","Ben Dahl","Cleo \"CJ\" Berg","Dev Rao"]
```

`id` alone is short for `id: .id`.

The first line gives four objects, one after another, and not a list of them. Often you want the list. `map(…)` does
something with every entry of a list and gives a list again. It's short for `[.[] | …]`:

```run
jq -c '.orders | map({id, pieces: (.items | length)})' orders.json
```

```output
[{"id":1041,"pieces":2},{"id":1042,"pieces":1},{"id":1043,"pieces":0},{"id":1044,"pieces":1}]
```

`map(select(.paid))` is a list with only the paid orders. Remember which of the two you have: after `.orders[]`, the
next filter sees one order at a time, after `.orders | map(…)` the whole list. `length`, `add` and `sort_by` need the
list.

## 9. Calculate

`add` adds up a list. What does each order cost?

```run
jq -c '.orders[] | .items | map(.qty * .price) | add' orders.json
```

```output
229
"444444444444444444444444444444444444444444444"
null
24.5
```

Two traps in one go. `"4"` is a text, and a text times 45 is that text 45 times. An empty list has no sum, so there
`add` gives `null`. `tonumber` makes a number of the text and leaves numbers alone (`tostring` goes the other way), and
`// 0` is for the empty list:

```run
jq '.orders[] | .items | map((.qty | tonumber) * .price) | add // 0' \
  orders.json
```

```output
229
180
0
24.5
```

Sums of prices sometimes end in something like `74.69999999999999`. `. * 100 | round / 100` rounds to two decimals.

Long numbers have a trap of their own. From about 16 digits on, `jq` can't calculate exactly:

```run
echo '{"id": 1234567890123456789}' | jq '.id, .id + 1'
```

```output
1234567890123456789
1234567890123456800
```

Pick such ids out, but don't calculate with them. Versions before 1.7, as on Ubuntu 22.04, round even the first one, and
take two neighbouring ids for the same. If the server also offers the id as a text, take that.

## 10. Sort, and the first or last

The two latest orders, the order with the fewest items, and every article once:

```run
jq -c '.orders | sort_by(.at) | reverse | .[:2] | map(.id)' orders.json
jq '.orders | min_by(.items | length) | .id' orders.json
jq -c '[.orders[].items[].sku] | unique' orders.json
```

```output
[1044,1043]
1043
["chair","desk","lamp"]
```

`sort_by` takes a filter that says what to sort by, or several with commas: `sort_by(.customer.city, .id)`. Numbers go
from small to large, and `sort_by(-.id)` turns that round. `.[:2]` is the list of the first two entries. `min_by` and
`max_by` take the smallest and the largest one, and `unique_by` keeps one entry for each value.

If the values are of different kinds, `null` comes first, then `false`, `true`, numbers and texts.

## 11. A total for each city

`group_by` sorts a list and makes a list of groups out of it. Look at that first:

```run
jq -c '.orders | group_by(.customer.city) | map(map(.id))' orders.json
```

```output
[[1043],[1041,1044],[1042]]
```

Three cities, three groups: nothing, Bergen, Oslo. Every group is a list of whole orders. The city is the same in all of
them, so take it from the first:

```run
jq -r '.orders | group_by(.customer.city)[]
  | [.[0].customer.city // "unknown",
     length,
     (map(.items[] | (.qty | tonumber) * .price) | add // 0)]
  | @tsv' orders.json
```

```output
unknown	1	0
Bergen	2	253.5
Oslo	1	180
```

A filter can go over several lines. The last value goes through all items of all orders in the group.

## 12. A value from the shell

In single quotes, the shell's variables aren't filled in. Hand them over with `--arg`, first the name, then the value:

```run
name='Cleo "CJ" Berg'
jq --arg who "$name" '.orders[] | select(.customer.name == $who) | .id' \
  orders.json
```

```output
1043
```

Don't put the filter in double quotes to paste the variable in. With the quotes in this name, you'd get a syntax error,
and a value from outside could change what the filter does.

`--arg` always makes a text, and for `jq` a text is never equal to a number. `--argjson` hands over a number, `true`, or
any other JSON:

```run
id=1042
jq --arg id "$id" '.orders[] | select(.id == $id) | .paid' orders.json
jq --argjson id "$id" '.orders[] | select(.id == $id) | .paid' orders.json
```

```output
false
```

Only the second line found the order. The first one said nothing at all. If the value isn't a number, or other JSON,
`jq` stops with `invalid JSON text passed to --argjson`.

## 13. Dates

JSON has no dates, only texts. Written like here, with the year first and all in the same time zone (`Z` is UTC), they
can be compared and cut as they are:

```run
jq '.orders[] | select(.at >= "2026-06-02") | .id' orders.json
jq -c '[.orders[].at[:10]] | unique' orders.json
```

```output
1043
1044
["2026-06-01","2026-06-02","2026-06-03"]
```

To calculate, `fromdate` makes seconds of them, counted from 1970, and `todate` goes back. Each order should be packed
within two days:

```run
jq -r '.orders[] | .at | fromdate + 2 * 86400 | todate' orders.json
jq -r '.orders[0].at | fromdate | strftime("%d.%m.%Y %H:%M")' orders.json
```

```output
2026-06-03T08:12:00Z
2026-06-03T15:40:00Z
2026-06-04T09:05:00Z
2026-06-05T11:30:00Z
01.06.2026 08:12
```

`fromdate` knows only this one way of writing, with a `Z` at the end. Cut off fractions of a second first:
`sub("\\.[0-9]+"; "") | fromdate`. For times that end in `+02:00`, take [`date -d`](/guides/dates-and-times/).
`strftime` prints UTC, `strflocaltime` the time of your own time zone.

## 14. In a script

With `-e`, `jq` fails if the last result is `false` or `null`, or if there's none. So `if` can ask it. A broken file
ends up in `else` too, with an error message:

```run
if jq -e '.orders | all(.paid)' orders.json > /dev/null; then
  echo "everything is paid"
else
  echo "somebody still has to pay"
fi
```

```output
somebody still has to pay
```

For a loop, `-c` puts every entry on a line of its own, whatever is in it:

```run
jq -c '.orders[] | select(.items != [])' orders.json |
  while IFS= read -r order; do
    id=$(jq -r '.id' <<< "$order")
    jq -r '.items[].sku' <<< "$order" > "pack-$id.txt"
    echo "wrote pack-$id.txt"
  done
cat pack-1041.txt
```

```output
wrote pack-1041.txt
wrote pack-1042.txt
wrote pack-1044.txt
lamp
desk
```

This starts `jq` twice for every order, which is slow with thousands of them. If you need only a few simple values, let
one `jq` write them [with `@tsv`](/guides/read-csv-and-json/), and `read` takes them apart.

To write JSON, let `jq` do that too. `-n` means that there's nothing to read:

```run
name='Eva "Evi" Lund'
jq -nc --arg name "$name" --argjson qty 2 \
  '{customer: {name: $name}, items: [{sku: "lamp", qty: $qty}]}'
printf '%s\n' lamp desk 'oak chair' | jq -Rnc '[inputs]'
```

```output
{"customer":{"name":"Eva \"Evi\" Lund"},"items":[{"sku":"lamp","qty":2}]}
["lamp","desk","oak chair"]
```

The second line makes a list from lines of text: `-R` reads them as text, and `inputs` is all of them.

## 15. Change the file

An assignment gives you the **whole document** back, with this one change in it. `=` puts in a new value. `|=`
calculates it from the old one, and `+=` adds something:

```run
jq '.orders[].items[].qty |= tonumber
  | (.orders[] | select(.id == 1042)).paid = true
  | .orders[3].items[0].qty += 1
  | del(.open)' orders.json > orders.new
jq -c 'keys, (.orders[] | [.id, .paid, .items[].qty])' orders.new
```

```output
["orders","shop"]
[1041,true,2,1]
[1042,true,4]
[1043,true]
[1044,true,2]
```

The parentheses around `.orders[] | select(…)` matter. Without them, the first `|` takes the orders out of the document,
and only the orders are left in the result, without the list and everything around it.

`jq` has no `-i` like `sed`. Write to a new file as above, look at it, and then replace the old one with
`mv orders.new orders.json`. In a script, put `&&` between the two, so that a failure leaves the old file alone:
`jq '…' orders.json > orders.new && mv orders.new orders.json`. If only you may read the old file, run
[`umask 077`](/commands/umask/) before that. Otherwise everybody can usually read the new one.

Never write `jq '…' orders.json > orders.json`. The shell empties the file before `jq` reads it.

## 16. One object per line

Logs and exports often have no list around them. Every line is an object of its own:

```run
jq -c '.orders[] | {id, paid}' orders.json > orders.jsonl
cat orders.jsonl
```

```output
{"id":1041,"paid":true}
{"id":1042,"paid":false}
{"id":1043,"paid":true}
{"id":1044,"paid":true}
```

`jq` runs the filter for each of them, so there's no `.[]`. If you need all at once, to count or to sort, `--slurp`
(`-s`) puts them into a list first:

```run
jq 'select(.paid | not) | .id' orders.jsonl
jq -s 'map(select(.paid)) | length' orders.jsonl
```

```output
1042
3
```

`-s` also puts several files together: `jq -s 'map(.orders) | add' page-*.json` makes one list of the orders from all
pages.

## 17. A program in a file

When the filter has more than a few lines, give it a file. There are no quotes around it any more, and there's room for
comments:

```run
cat > report.jq <<'END'
# Orders and turnover per city, the best first.
# Usage: jq -r --argjson min AMOUNT -f report.jq orders.json

# What one order costs. Some quantities come as text.
def amount: .items | map((.qty | tonumber) * .price) | add // 0;

.orders
| map({city: (.customer.city // "unknown"), amount: amount})
| group_by(.city)
| map({city: .[0].city, orders: length, total: (map(.amount) | add)})
| map(select(.total >= $min))
| sort_by(-.total)
| ["CITY", "ORDERS", "TOTAL"], (.[] | [.city, .orders, .total])
| @tsv
END
jq -r --argjson min 100 -f report.jq orders.json | column -t -s $'\t'
```

```output
CITY    ORDERS  TOTAL
Bergen  2       253.5
Oslo    1       180
```

- `def` gives a filter a name. It ends with `;`.
- The second line of the filter keeps only what the report needs. All later ones are shorter for it.
- The comma in the line before the last gives the heading first, then one list for each city.
- [`column`](/commands/column/) makes straight columns of the tabs.

Write such a program one line at a time. If you stop after any of the lines that begin with `|`, you see what the next
one will get.

## What you have used

| Filter | Gives |
|---|---|
| `.a.b`, `.[0]`, `.[-1]`, `.[:2]` | a value, an entry, the last one, the first two |
| `.[]` | every entry, one after another |
| `[ … ]`, `{ … }` | a new list, a new object |
| `select( )`, `map( )` | the entries that fit; every entry changed |
| `length`, `keys`, `type`, `has("a")` | what is in there |
| `// "x"`, `?` | something else in place of `null`; no error |
| `tonumber`, `tostring` | the other kind of value |
| `add`, `min_by( )`, `max_by( )`, `any( )`, `all( )` | one result from a list |
| `sort_by( )`, `group_by( )`, `unique`, `reverse` | the list in another order, or in groups |
| `"\( )"`, `join(", ")`, `@csv`, `@tsv` | text |

| Option | For |
|---|---|
| `-r` | text without quotes |
| `-c` | one line per result |
| `-e` | `if` |
| `-n` | building JSON from nothing |
| `-s` | all input as one list |
| `--arg`, `--argjson` | values from the shell |

## When something else is better

- **YAML:** `jq` can't read it. [`yq`](https://github.com/mikefarah/yq) can, with nearly the same filters, but two
  different programs have this name, so check which one you have.
- **CSV and columns:** [`awk`](/guides/awk-step-by-step/).
- **Several files that belong together, or more than a page of filter:** a language such as
  [Python](/guides/bash-or-python/) is easier to read and to test.

## If it doesn't do what you expect

- **It prints nothing.** A `select` never fits: a text compared with a number, a spelling mistake, or one step too far
  down. Take away the filters from the end, one by one, until something appears.
- **`Cannot index array with string`**, and the name behind it: it's a list. Write `.orders[].id`, not `.orders.id`.
- **`Ada/0 is not defined`**: a text needs double quotes, as in `.name == "Ada"`. After `.first-name`, it's `name/0`: `jq`
  takes the dash for a minus. Write `."first-name"`.
- **`syntax error, unexpected end of file`**: a parenthesis or a bracket isn't closed.
- **`command not found`**, or ``syntax error near unexpected token `('``: that's Bash, not `jq`. The single quotes around the
  filter are missing.
- **Only a `>` appears.** There's an apostrophe in the filter. It ends the single quotes, and the shell waits for the next
  one. Press Ctrl+C. In a file, as in step 17, apostrophes do no harm.
- **An order is there twice.** There's a `[]` inside the braces: `{id, sku: .items[].sku}` gives one object for every
  item, and none for an order without items. Collect them: `{id, skus: [.items[].sku]}`.
