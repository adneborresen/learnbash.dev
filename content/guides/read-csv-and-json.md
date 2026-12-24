---
title: Read CSV and JSON in Bash
description: "Take values out of CSV files and JSON in a script: with read, awk and jq, and when each of them is the wrong tool."
category: Write better scripts
keywords: [parse csv bash, parse json bash, jq tutorial, comma separated values, read columns, json to csv, api response, loop over json array, excel, csv file, csv, json file]
related: [commands/jq, guides/jq-step-by-step, commands/awk, syntax/read-lines, commands/cut, commands/curl]
exercises: [split-the-record, read-the-json, pick-from-the-json, pass-a-value, cheapest-per-category, csv-column, orders-from-json]
setup: |
  printf 'item,stock,price\ndesk lamp,4,30\nbookend,0,12\npen tray,17,8\n' > stock.csv
  printf 'id,item,price\n7,"Lamp, blue",30\n8,Bookend,12\n' > export.csv
  cat > orders.json <<'EOF'
  {"shop": "Harbour", "orders": [
    {"id": 1041, "item": "desk lamp", "pieces": 2, "customer": {"city": "Bergen"}},
    {"id": 1042, "item": "bookend", "pieces": 5, "customer": {"city": "Oslo"}},
    {"id": 1043, "item": "pen tray", "pieces": 1, "customer": {"city": "Bergen"}}
  ]}
  EOF
---

CSV and JSON are the two formats that other programs hand you. Bash has no command for either, but
the tools around it do: `awk` for simple CSV, `jq` for JSON.

## CSV

A line for each record, commas between the fields, often a first line with names:

```run
cat stock.csv
```

```output
item,stock,price
desk lamp,4,30
bookend,0,12
pen tray,17,8
```

### One column

```run
tail -n +2 stock.csv | cut -d, -f1
```

```output
desk lamp
bookend
pen tray
```

`tail -n +2` begins with the second line, so the names of the columns are left out.

### Select and calculate: awk

`awk` splits each line at the character after `-F`. `NR > 1` skips the first line:

```run
awk -F, 'NR > 1 && $2 == 0 { print $1 " is sold out" }' stock.csv
awk -F, 'NR > 1 { sum += $2 * $3 } END { print sum }' stock.csv
```

```output
bookend is sold out
256
```

If you can do it in `awk`, do. It's much faster than a loop in Bash.

### Do something for each line: read

A loop is right when a command has to run for each record:

```run
{
  read -r header
  while IFS=, read -r item stock price; do
    echo "$item: $stock pieces at $price"
  done
} < stock.csv
```

```output
desk lamp: 4 pieces at 30
bookend: 0 pieces at 12
pen tray: 17 pieces at 8
```

`IFS=,` in front of `read` splits this one line at commas, and nothing else in the script changes.
The first `read` takes away the line with the names. The braces make both `read`s use the same file.

An empty field stays empty, as it should. If there are more fields than names, the last name gets
the rest. If the file doesn't end with a line break, `read` reports a failure for the last line and
the loop leaves it out; `while IFS=, read -r item stock price || [[ $item ]]; do` includes it.

### When that goes wrong

Spreadsheets put quotes around a field that contains a comma. Splitting at every comma breaks such a
field in two:

```run
cut -d, -f2 export.csv
```

```output
item
"Lamp
Bookend
```

GNU awk 5.3 and later reads real CSV with `--csv`. The quotes are gone, and the field is whole:

```run
awk --csv 'NR > 1 { print $1 ": " $2 }' export.csv
```

```output
7: Lamp, blue
8: Bookend
```

`awk --version` shows which one you have. Many servers have an older one: Ubuntu 24.04 comes with `mawk`, and its `gawk` is 5.2. Then use a program
made for it: `csvcut` from csvkit, `mlr`, or a few lines of Python, whose `csv` module knows all the
rules. Or ask for the export with tabs instead of commas.

Two more surprises in files from a spreadsheet: `\r` at the end of each line, and invisible bytes at
the beginning. This removes both:

```sh
sed -e '1s/^\xEF\xBB\xBF//' -e 's/\r$//' export.csv > clean.csv
```

## JSON

Don't read JSON with `grep` or `cut`. The same data can be written on one line or on fifty, and in
another order. [`jq`](/commands/jq/) understands it.

### Take out a value

```run
jq '.shop' orders.json
jq -r '.shop' orders.json
```

```output
"Harbour"
Harbour
```

`-r` prints the text itself, without the quotes of JSON. In scripts you nearly always want `-r`.

A path leads to a value: `.orders[0].customer.city` is the city of the first order. `.orders[]`
means each of them:

```run
jq -r '.orders[].item' orders.json
```

```output
desk lamp
bookend
pen tray
```

### Choose and count

`jq` has its own pipe, inside the quotes. `select` keeps what fits:

```run
jq -r '.orders[] | select(.customer.city == "Bergen") | .id' orders.json
jq '.orders | length' orders.json
jq '[.orders[].pieces] | add' orders.json
```

```output
1041
1043
3
8
```

### A value from Bash

Don't paste a variable into the program text. A quote in the value would break it. Hand it over with
`--arg`:

```run
city="Oslo"
jq -r --arg c "$city" \
  '.orders[] | select(.customer.city == $c) | .item' orders.json
```

```output
bookend
```

### Loop over JSON

Let `jq` write one line for each entry, with tabs between the fields, and read that:

```run
while IFS=$'\t' read -r id item pieces; do
  echo "order $id: $pieces x $item"
done < <(jq -r '.orders[] | [.id, .item, .pieces] | @tsv' orders.json)
```

```output
order 1041: 2 x desk lamp
order 1042: 5 x bookend
order 1043: 1 x pen tray
```

One call of `jq` is enough for the whole file. Calling it three times for each order would be slow.

Tabs have a catch: `read` treats several in a row as one, so an empty field in the middle moves the
others to the left. If a value can be missing, write something in its place:
`[.id, .item // "-", .pieces]`.

### From JSON to CSV

```run
jq -r '.orders[] | [.id, .item, .customer.city] | @csv' orders.json
```

```output
1041,"desk lamp","Bergen"
1042,"bookend","Oslo"
1043,"pen tray","Bergen"
```

### Write JSON

Let `jq` do this too. It adds the quotes and escapes what needs it:

```run
note='4" screws, sold in "tens"'
jq -n -c --arg note "$note" --argjson pieces 10 \
  '{note: $note, pieces: $pieces}'
```

```output
{"note":"4\" screws, sold in \"tens\"","pieces":10}
```

`--arg` hands over text, `--argjson` a number, `true` or a piece of JSON.

## From the web

An answer from a web address can fail in two ways: the server can say no, or the answer can lack
what you need. Check for both:

```sh
json=$(curl -fsS https://api.example.com/orders/1041) || exit 1
item=$(jq -er '.item' <<< "$json") || { echo "no item in the answer" >&2; exit 1; }
```

`curl -f` fails when the server reports an error. `jq -e` fails when the result is `null` or
`false`, which is what you get for a name that isn't there.

## Which tool?

| The task | Use |
|---|---|
| A column of a simple file | `cut`, `awk` |
| Sums and conditions over a CSV | `awk` |
| Run a command for each record | `while IFS=, read -r …` |
| CSV with quotes | `awk --csv`, csvkit, Python |
| Anything with JSON | `jq` |
| Several files joined, complicated rules | Python, or a small database such as SQLite |
