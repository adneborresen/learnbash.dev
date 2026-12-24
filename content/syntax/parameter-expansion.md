---
title: "Parameter expansion: `${…}`"
description: "Changes a variable's value while it's being used: defaults, cutting, replacing, capitals. All forms in one overview."
category: Variables and expansion
keywords: ["${}", curly braces, "dollar brace", variable substitution, "overview of ${} forms", indirect variable]
related: [syntax/default-values, syntax/string-operations, syntax/arrays, syntax/positional-parameters, errors/bad-substitution]
exercises: [a-sensible-default, parts-of-a-path, replace-in-place, pieces-of-text]
---

## The value, with a change

`${name}` is the same as `$name`. After the name, inside the braces, you can say what should happen to the
value:

```run
file=reports/march.csv
echo "${file%.csv}.pdf"
echo "${file##*/}"
echo "${file^^}"
```

```output
reports/march.pdf
march.csv
REPORTS/MARCH.CSV
```

The variable itself doesn't change. To keep the result, assign it: `file=${file%.csv}.pdf`.

## All forms at a glance

If it's empty or missing: [default values](/syntax/default-values/).

| Form | What you get |
|---|---|
| `${v:-text}` | `text`, if `v` is unset or empty |
| `${v:=text}` | the same, and `v` is set to it |
| `${v:?message}` | stops the script with the message |
| `${v:+text}` | `text`, if `v` has a value; otherwise nothing |

Cutting and replacing: [strings](/syntax/string-operations/).

| Form | What you get |
|---|---|
| `${#v}` | how many characters it has |
| `${v:2:3}` | 3 characters, starting after the first 2 |
| `${v#pattern}`, `${v##pattern}` | without the shortest or longest match at the beginning |
| `${v%pattern}`, `${v%%pattern}` | without the shortest or longest match at the end |
| `${v/old/new}`, `${v//old/new}` | the first match replaced, or all of them |
| `${v^}`, `${v^^}` | first letter, or everything, in capitals |
| `${v,}`, `${v,,}` | the same in small letters |

Lists: [arrays](/syntax/arrays/).

| Form | What you get |
|---|---|
| `${a[0]}`, `${a[@]}` | the first element, all elements |
| `${#a[@]}` | how many elements |
| `${!a[@]}` | the indexes or keys |

To remember which is which: on a US keyboard `#` is left of `%`, and `#` cuts on the left, `%` on the
right.

## It works on arguments too

`$1` and `$@` can be changed the same way:

```run
cat > backup-name.sh <<'END'
echo "${1##*/}-${2:-daily}.tar.gz"
END
bash backup-name.sh /srv/shop
bash backup-name.sh /srv/shop weekly
```

```output
shop-daily.tar.gz
shop-weekly.tar.gz
```

On `"$@"` and on arrays, the change applies to each element:

```run
photos=(lamp.png desk.png)
echo "${photos[@]%.png}"
```

```output
lamp desk
```

## Two that are less known

`${!name}` reads a variable whose name is in another variable. `${name@Q}` writes the value with quotes, so
that you can see exactly what's in it, or paste it into a command.

```run
price_lamp=24
which=price_lamp
echo "${!which}"
note="it's 5 pm"
echo "${note@Q}"
```

```output
24
'it'\''s 5 pm'
```

Instead of variables with names like `price_lamp`, an
[associative array](/syntax/associative-arrays/) is usually clearer.

## Usual mistakes

- **`bad substitution`.** Bash doesn't know what's in the braces. Often it's a space, as in `${ name }`, or a
  command that belongs in `$(…)`, or the script runs with `sh`.
- **`$file%.csv`** without braces is the value followed by the text `%.csv`.
- **A `$` too many.** Inside, the name has no dollar: `${file%.csv}`, not `${$file%.csv}`.
- **Old Bash on a Mac.** Version 3.2 doesn't have `^^`, `,,` and `@Q`. Use `tr '[:lower:]' '[:upper:]'` there,
  or install a newer Bash.
