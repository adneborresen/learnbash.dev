---
id: pass-a-value
title: Pass a value in
module: regex-sed-awk
concept: "Giving an awk program a value from the shell"
introduces: ["awk -v"]
reuses: ["awk -F", "$1", quoted variables, quoting, "./"]
check: state
edit: [stops.sh]
---

## Story

In the morning, each of the shop's drivers gets a town and a sheet with the deliveries there. Wambui has
written `~/stops.sh` to print the sheets. `./stops.sh Leeds` should print the four deliveries for Leeds.
It prints nothing. There is no error message either, and the town is certainly in the file.

## Goal

Change `~/stops.sh` so that it prints every line of `~/deliveries.txt` for the town it's given, as a
complete line:

```
$ ./stops.sh Newport
7102;Hotel Meridian;Newport;5
7109;Library;Newport;2
7116;The Old Mill;Newport;1
```

- The town is the **third field**, and it has to be the same from beginning to end. Newport Pagnell isn't
  Newport, and Newport Boats is a customer in Hull.
- It must also work for a town with a space in its name: `./stops.sh "Milton Keynes"`.
- For a town without deliveries, the script prints nothing.

Leave `~/deliveries.txt` as it is.

## Hint 1

`"$1"` is right for a Bash command. But this one stands inside the program for `awk`, and that is in single
quotes. Bash doesn't touch anything in there. So which town does `awk` really look for?

## Hint 2

`awk` has variables of its own, and it can't see those of the script. With the option `-v` you can give it
one before it starts: `awk -v NAME=VALUE 'PROGRAM' FILE`. The value is outside the single quotes, so there
Bash can fill it in.

Inside the program, the variable has no `$` and no quotes.

## Hint 3

The line becomes:

```sh
awk -F ';' -v town="$1" '$3 == ...' ~/deliveries.txt
```

Instead of the three dots, write the name of the new variable, just as it is.

## Explanation

Two languages meet on this line, and both have a `$1`. For Bash, it is the first argument of the script. For
`awk`, it is the first field. The single quotes decide who gets to read it:

| In the program | What `awk` compares field 3 with |
|---|---|
| `$3 == "$1"` | the text `$1`, a dollar sign and a one. No town is called that |
| `$3 == $1` | field 1, so the number of the delivery |
| `$3 == town`, with `-v town="$1"` | the first argument of the script |

**`-v`** creates a variable in `awk` before the first line is read, so it's there in `BEGIN` as well. Its
name is up to you. For several values, write several `-v`:

```sh
awk -F ';' -v town="$1" -v min="$2" '$3 == town && $4 >= min' ~/deliveries.txt
```

If the value and the field both look like numbers, `awk` compares them as numbers.

The usual mistakes:

- **`-v town=$1`** without the double quotes works for Leeds. For Milton Keynes, Bash makes two words of it,
  `awk` takes `Keynes` for the program, and then it complains that there is no file called `$3 == town`.
- **`$3 == $town`** has a `$` too many. In `awk`, a `$` means a field. As a number, `Leeds` counts as 0, and
  `$0` is the whole line, which is never the same as its third field.
- **Double quotes around the whole program** let Bash fill in everything, also the `$3`.

In older scripts you will come across `'$3 == "'"$1"'"'`: the single quotes end, Bash adds the value, the
single quotes begin again. It works until a value contains a quote or a backslash. Then it becomes a part of
the program and changes it. With `-v`, a value stays a value.

There is one exception: `-v` turns `\t` into a tab and `\n` into a new line, so a Windows path wouldn't arrive
as it was.

`sed` has nothing like `-v`. There, the program goes into double quotes if you need a variable in it:
`sed "s/TOWN/$town/"`. Then the value does become a part of the program, so a `/` or an `&` in it causes
trouble.
