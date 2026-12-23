---
id: watch-it-think
title: Watch it think
module: robust-scripts
concept: "bash -x: see every command as it runs"
introduces: ["bash -x"]
reuses: [case, "$( )", cut, sed s, grep, "(( ))", variables]
check: state
edit: [shipping.sh]
---

## Story

Ingrid from Norway has complained: she paid 15 euros for shipping, not 6. She is right.
`~/shipping.sh` charges 15 euros to everybody whose order isn't free. Two colleagues have read the
script from top to bottom and found nothing. The list of prices is correct, and so are the orders.

## Goal

Find the cause and repair `~/shipping.sh`. For an order like those in `~/orders`, it should print
`Shipping: 6 EUR` with the right number:

| Country | Shipping |
|---|---|
| Norway, Sweden | 6 |
| Australia, New Zealand | 24 |
| any other | 15 |
| any country, from a total of 100 on | 0 |

Try `./shipping.sh orders/1041.txt` and the other orders. Leave the files in `~/orders` as they are: the
website writes them like that.

This time, don't start by staring at the script. Let Bash show you what it does.

## Hint 1

`*)` in the `case` is reached although the country looks right. So the variable must hold something
other than what you think. Bash can show you each command just before it runs, with all variables filled
in. That takes an option of `bash`, not a change in the script.

## Hint 2

Run `bash -x ./shipping.sh orders/1041.txt`. Each line with a `+` is a command as Bash runs it. Look for
the line with `country=`. If a value contains anything unusual, Bash puts it in quotes, so you can see
exactly where it begins and where it ends.

## Hint 3

The line says `country=' Norway'`, with a space in front: `cut` splits at the colon, and the space after
the colon belongs to the second field. Take `country: ` away as a whole instead:

```sh
country=$(grep "^country:" "$1" | sed 's/^country: //')
```

Then try the order from New Zealand, too.

## Explanation

**`bash -x SCRIPT`** runs a script and shows every command with its values before it runs. This is called a
trace:

```
++ grep '^country:' orders/1041.txt
++ cut -d : -f 2
+ country=' Norway'
++ grep '^total:' orders/1041.txt
++ cut -d : -f 2
+ total=' 80'
+ case $country in
+ shipping=15
+ ((  total >= 100  ))
+ echo 'Shipping: 15 EUR'
Shipping: 15 EUR
```

One `+` is a command of the script, `++` a command inside `$( )`. Lines without a `+` are the normal
output. The trace goes to the error output, so `2> trace.txt` saves it.

Read it like this: go backwards from the wrong result to the first line that isn't as you expected.
`shipping=15` is wrong, but the reason is further up: `' Norway'` with a space isn't `Norway`. The space
was there in the file all the time, where nobody notices it.

`total` has the same space in front, and yet the free shipping always worked, because `(( ))` ignores
spaces. That one case was right made the mistake harder to find.

**Repair the cause, not the symptom.** Another line for `" Norway"` in the `case` would have made Ingrid
happy, and left the customers in Sweden to complain next. `cut -d " " -f 2` works for both of them, and
gives `New` for New Zealand. Before you repair something, say in one sentence what was wrong. Then test a
case that nobody has complained about.

To trace only a part of a long script, write `set -x` before it and `set +x` after it. Take care with
scripts that contain passwords: the trace shows those, too.
