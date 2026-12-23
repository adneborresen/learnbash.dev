---
id: csv-column
title: Pick a column by name
kind: script
level: Hard
topics: [text, arrays, robust scripts]
check: state
edit: [csvcol]
---

## Task

`cut -d , -f 4` works until somebody adds a column to the export. Write `~/csvcol`, which finds a
column by the name in the first line instead of its position:

```sh
./csvcol price orders.csv
```

```
8.50
24.00
14.00
39.00
51.00
```

- It prints the values of that column, one per line, without the name. An empty value gives an empty
  line, so that every row has its line.
- The name must match completely: `price` is neither `unit price` nor `Price`.
- Names can contain spaces and other characters, such as `total (EUR)`.
- Files from Excel have Windows line endings. None of that may appear in the output, and the last
  column must be found by its name too.
- **No such column:** a message on the error output that contains the name you asked for, and exit
  status 1.
- **The file can't be read, or there aren't exactly two arguments:** a message on the error output,
  and exit status 2.
- When something is wrong, there is nothing on the normal output.

Fields are separated by commas and contain neither commas nor quotes themselves. `orders.csv` and
`visits.csv` are there to try it on.

## Hint 1

Two steps. First read only the first line, take it apart, and find out the position of the name. If
there is none, stop there. Then go through the rest of the lines with the position you found. Look
at `visits.csv` with `cat -A` to see what makes its last column difficult.

## Hint 2

`IFS=, read -r -a names < "$file"` splits the first line into an array, and `line=${line%$'\r'}`
removes a Windows line ending. Compare the names in a loop over `"${!names[@]}"`. For the other
lines, either do the same again, or remove the `\r` with `tr -d '\r'` and use `tail -n +2` and `cut`
with the position plus 1.

## Explanation

The first line decides, the rest is a job for `cut`:

```sh
IFS=, read -r -a names < <(tr -d '\r' < "$file")
position=0
for i in "${!names[@]}"; do
  if [ "${names[i]}" = "$column" ]; then
    position=$((i + 1))
    break
  fi
done
if ((position == 0)); then
  echo "No column \"$column\" in $file. It has: ${names[*]}" >&2
  exit 1
fi
tr -d '\r' < "$file" | tail -n +2 | cut -d , -f "$position"
```

Array positions begin at 0, `cut` counts from 1.

Comparing with `=` is important. `grep price` would also find `unit price`, and a dot or a star in a
name means something else to `grep`.

A line of a Windows file ends with `\r\n`. For Linux, the `\r` belongs to the text. The name of the
last column is then not `returns` but `returns\r`, which looks the same on the screen. If a
comparison fails although both sides look equal, `cat -A` shows what is really there: `^M` is the
`\r`.

"No such column" and "no such file" have different exit statuses, so another script can react
differently. And the script fails before it prints anything. An empty result would look like a
column without values.

`awk` does all of it in one go, because it takes lines apart by itself:

```sh
awk -F , -v name="$column" '
  { sub(/\r$/, "") }
  NR == 1 {
    for (i = 1; i <= NF; i++) if ($i == name) c = i
    if (!c) { print "No column " name > "/dev/stderr"; exit 1 }
    next
  }
  { print $c }' "$file"
```

Real CSV files can have fields in quotes with commas inside: `"Mug, blue",8.50`. None of these
scripts can read that. GNU `awk` 5.3 has the option `--csv` for it.
