---
title: awk, step by step
description: "Learn awk on one small table: columns, conditions, sums, totals per name, tidy reports, text functions, and a program in a file of its own."
category: Understand the shell
keywords: [awk tutorial, learn awk, awk for beginners, awk examples, awk script, BEGIN and END, awk arrays, awk printf, sum by group, column report, awk -f]
related: [commands/awk, guides/jq-step-by-step, guides/sed-step-by-step, guides/which-text-tool, guides/read-csv-and-json, howto/sum-a-column, guides/bash-or-python]
exercises: [rows-that-match, add-it-up, totals-per-name, a-tidy-report]
setup: |
  cat > hours.csv <<'XSETUPX'
  date,name,task,hours
  2026-06-01,Ines,packing,6.5
  2026-06-01,Karim,returns,3
  2026-06-02,Ines,packing,7
  2026-06-02,Lotte,stock count,4.5
  2026-06-03,Karim,Packing,8
  2026-06-03,Ines,returns,2.5
  XSETUPX
---

`awk` reads a file line by line, cuts each line into columns, and does with them what you say. The
[awk page](/commands/awk/) is for looking things up. This guide starts at the beginning and ends with a
finished report, always on the same table: who worked how long in the warehouse.

```run
cat hours.csv
```

```output
date,name,task,hours
2026-06-01,Ines,packing,6.5
2026-06-01,Karim,returns,3
2026-06-02,Ines,packing,7
2026-06-02,Lotte,stock count,4.5
2026-06-03,Karim,Packing,8
2026-06-03,Ines,returns,2.5
```

## 1. Print a column

```run
awk -F , '{ print $2 }' hours.csv
```

```output
name
Ines
Karim
Ines
Lotte
Karim
Ines
```

- The program is the text in single quotes. The quotes keep the shell from filling in `$2` itself.
- What is in the braces is done **for every line**. There's no loop to write.
- `$2` is the second column. `awk` calls the columns fields.
- `-F ,` says that commas separate them. Without it, fields end at spaces and tabs, any number of them. That's
  right for the output of `ps` or `df`, and wrong here, where only one line has a space.

Several values with commas between them are printed with a space in between. Text goes in double quotes:

```run
awk -F , '{ print $2, "did", $3 }' hours.csv | tail -n 2
```

```output
Karim did Packing
Ines did returns
```

## 2. Where am I? NR and NF

`NR` is the number of the current line, `NF` the number of fields in it. `$NF` is therefore the last field, and
`$0` is the whole line.

```run
awk -F , '{ print NR, NF, $NF }' hours.csv | head -n 3
```

```output
1 4 hours
2 4 6.5
3 4 3
```

With files from elsewhere, look at `NF` first. If it isn't the same in every line, there's a comma inside a value
or a line is damaged.

## 3. Only some lines

A condition in front of the braces chooses the lines:

```run
awk -F , '$2 == "Ines" { print $1, $4 }' hours.csv
awk -F , 'NR > 1 && $4 >= 7 { print $2, $4 }' hours.csv
```

```output
2026-06-01 6.5
2026-06-02 7
2026-06-03 2.5
Ines 7
Karim 8
```

`&&` is "and", `||` is "or", `!` is "not". `NR > 1` leaves out the heading. Without it, `name hours` would be printed
too: `hours` isn't a number, so `awk` compares it with 7 as text.

A pattern between slashes is searched for in the whole line, and with `~` in one field. If you leave out the
braces, the line is printed as it is:

```run
awk -F , '$3 ~ /count|returns/' hours.csv
```

```output
2026-06-01,Karim,returns,3
2026-06-02,Lotte,stock count,4.5
2026-06-03,Ines,returns,2.5
```

## 4. Several rules

A condition with its braces is a rule. A program can have as many as you like. Every line goes through all of
them, from top to bottom:

```run
awk -F , '
  NR == 1   { next }
  $4 > 6    { print $2, "had a long day:", $4 }
  $4 < 3    { print $2, "had a short one:", $4 }
' hours.csv
```

```output
Ines had a long day: 6.5
Ines had a long day: 7
Karim had a long day: 8
Ines had a short one: 2.5
```

`next` goes on to the next line of the file at once, so the other rules never see the heading.

## 5. Before the first line and after the last

`BEGIN` runs before anything is read, `END` when everything has been read. In between, variables keep their
values. That's all it takes for a sum:

```run
awk -F , '
  BEGIN  { print "Adding up ..." }
  NR > 1 { sum += $4 }
  END    { print sum, "hours in", NR - 1, "entries" }
' hours.csv
```

```output
Adding up ...
31.5 hours in 6 entries
```

Variables have no `$`, that's only for fields. They needn't be created either: a new one is empty, which counts as
0 in a calculation. `sum += $4` is short for `sum = sum + $4`.

`awk` calculates with decimals, which Bash can't.

## 6. A total for each name

An array is a variable with drawers. The name of the drawer goes in square brackets, and can be any text, such as
a field:

```run
awk -F , '
  NR > 1 { total[$2] += $4 }
  END    { for (name in total) print name, total[name] }
' hours.csv | sort
```

```output
Ines 16
Karim 11
Lotte 4.5
```

The first line with `Ines` makes the drawer `total["Ines"]`, the later ones add to it. `for (name in total)` goes
through the names of the drawers, in no particular order. That's why `sort` is behind it.

Counting works the same way: `count[$2]++` adds 1. Two fields can name a drawer together, separated by a space
here. How often did everybody do each task?

```run
awk -F , '
  NR > 1 { count[$2 " " $3]++ }
  END    { for (both in count) print both, count[both] }
' hours.csv | sort
```

```output
Ines packing 2
Ines returns 1
Karim Packing 1
Karim returns 1
Lotte stock count 1
```

## 7. Tidy columns

`print` puts one space between values. `printf` gives every value a place of its own:

```run
awk -F , 'NR > 1 { printf "%-8s %-12s %5.1f\n", $2, $3, $4 }' hours.csv
```

```output
Ines     packing        6.5
Karim    returns        3.0
Ines     packing        7.0
Lotte    stock count    4.5
Karim    Packing        8.0
Ines     returns        2.5
```

| Part | Means |
|---|---|
| `%-8s` | Text, 8 characters wide, on the left |
| `%5.1f` | A number, 5 characters wide, with one decimal |
| `%d` | A whole number; decimals are cut off |
| `\n` | The end of the line, which `printf` doesn't add by itself |

The first text is the form, the values follow after commas, in the same order.

## 8. A value from outside

In single quotes, the shell's variables aren't filled in. Hand them over with `-v`:

```run
who=Karim
awk -F , -v who="$who" '
  $2 == who { sum += $4 }
  END       { print who ": " sum + 0 }
' hours.csv
```

```output
Karim: 11
```

Two values next to each other, without a comma, are joined to one text: `who ": " sum`. The `+ 0` makes sure that
there's a 0 and not nothing if no line matches. In a `-v` value, a backslash is special: `\t` becomes a tab.

## 9. Change text

Somebody wrote `Packing` with a capital letter, so it would become a drawer of its own. `tolower` puts that right:

```run
awk -F , '
  NR > 1 { total[tolower($3)] += $4 }
  END    { for (task in total) print total[task], task }
' hours.csv | sort -rn
```

```output
21.5 packing
5.5 returns
4.5 stock count
```

These functions are enough for most work:

| Function | Result |
|---|---|
| `tolower(t)`, `toupper(t)` | The text in lower or upper case |
| `length(t)` | How many characters it has |
| `substr(t, 6, 2)` | 2 characters from the 6th on; without the last number, all the rest |
| `split(t, part, "-")` | Cuts the text into `part[1]`, `part[2]` … and returns how many there are |
| `sub(/old/, "new", t)` | Replaces the first match in `t`, which must be a field or a variable |
| `gsub(/old/, "new", t)` | Replaces all matches in `t`; without `t`, in the whole line |

The first four return something and leave the original alone. `sub` and `gsub` change it, and return how many
replacements they made. Don't write `$3 = gsub(…)`: that puts the number into the field.

```run
awk -F , 'NR > 1 {
  split($1, day, "-")
  gsub(/ /, "-", $3)
  print day[3] "." day[2] ".", substr($2, 1, 1), $3, length($3)
}' hours.csv | head -n 4
```

```output
01.06. I packing 7
01.06. K returns 7
02.06. I packing 7
02.06. L stock-count 11
```

To correct a column and keep the table, assign to the field and print the line:

```run
awk -F , -v OFS=, '
  NR > 1 { $3 = tolower($3) }
         { print }
' hours.csv | tail -n 2
```

```output
2026-06-03,Karim,packing,8
2026-06-03,Ines,returns,2.5
```

When a field changes, `awk` puts the line together again, with `OFS` between the fields. Without `-v OFS=,` these lines
would have spaces instead of commas. The file itself stays as it is.

## 10. A program in a file

When the program has more than a few lines, give it a file. There are no quotes around it any more, and there's
room for comments:

```run
cat > report.awk <<'EOF'
# Hours per person, with the longest day and a total.
# Usage: awk -v min=HOURS -f report.awk hours.csv

BEGIN {
  FS = ","
  form = "%-8s %6s %8s\n"
  printf form, "NAME", "HOURS", "LONGEST"
}

NR == 1 { next }

NF != 4 {
  print FILENAME ": line " NR " has " NF " fields" > "/dev/stderr"
  next
}

{
  total[$2] += $4
  sum += $4
  if ($4 > longest[$2]) longest[$2] = $4
}

END {
  for (name in total) {
    if (total[name] >= min) {
      printf form, name, total[name], longest[name] | "sort"
    }
  }
  close("sort")
  printf form, "all", sum, ""
}
EOF
awk -v min=10 -f report.awk hours.csv
```

```output
NAME      HOURS  LONGEST
Ines         16        7
Karim        11        8
all        31.5
```

What is new in it:

- `FS = ","` in `BEGIN` does the same as `-F ,`. So nobody can forget it.
- `form` keeps the form for `printf`, so that the heading and the lines can't drift apart.
- A rule without a condition runs for every line that is still there.
- `if (…) …` decides inside the braces. `else` exists too.
- `> "/dev/stderr"` sends a message to the error output. The second rule reports damaged lines instead of
  counting nonsense.
- `| "sort"` hands lines to another command, and `close("sort")` waits until it has printed them. Only then
  comes the last line.

This is how it looks with a damaged line at the end of the file:

```run
echo '2026-06-04,Lotte,4' | cat hours.csv - > june.csv
awk -f report.awk june.csv | tail -n 1
```

```output
june.csv: line 8 has 3 fields
all        31.5
```

## When something else is better

- **One column, one separator:** [`cut`](/commands/cut/) is shorter. **Find lines:** [`grep`](/commands/grep/).
  **Replace text:** [`sed`](/commands/sed/). [Which text tool](/guides/which-text-tool/) compares them.
- **CSV with quotes**, such as `"Desk, oak"`: `-F ,` cuts inside the quotes. Newer GNU versions have
  [`awk --csv`](/guides/read-csv-and-json/).
- **JSON:** [`jq`](/commands/jq/).
- **Several tables that belong together, dates to calculate with, or more than a page of program:** a language such
  as [Python](/guides/bash-or-python/) is easier to read and to test.

## If it doesn't do what you expect

- **Every line is printed whole.** The program is in double quotes, and the shell has replaced `$2` by nothing.
- **Nothing is printed.** Text without quotes is a variable: `$2 == Ines` compares with an empty one. Write
  `$2 == "Ines"`.
- **All lines match.** `$2 = "Ines"` with one `=` changes the field. Comparing needs `==`.
- **The last field never matches.** The file may have been made on Windows, and the last field ends with an
  invisible character. See [Windows line endings](/howto/windows-line-endings/).
- **`syntax error`** or **`unexpected newline`**: the `^` shows how far `awk` could read. Often a closing brace is
  missing before that.
- **Only a `>` appears.** There's an apostrophe in the program. It ends the single quotes, and the shell waits for the
  next one. Press Ctrl+C. In a file, as in step 10, apostrophes do no harm.
