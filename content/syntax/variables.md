---
title: "Variable: `name=value`"
description: A name for a value. Set it with name=value, without spaces, and use it with a dollar sign in front.
category: Variables and expansion
keywords: [assign, set variable, store a value, dollar sign, constant, readonly, string variable, concatenate strings, append to string, spaces around equals sign, "space around ="]
related: [syntax/quoting, syntax/environment-variables, syntax/command-substitution, syntax/default-values, syntax/special-variables]
exercises: [remember-a-value, keep-it-together]
---

## Set it, use it

```run
customer="Ada Holm"
orders=3
echo "$customer has $orders orders"
```

```output
Ada Holm has 3 orders
```

- **No spaces around the `=`.** With a space, Bash takes the name for a command.
- **No `$` when you set it**, a `$` when you use it.
- **Quotes when you use it.** `"$customer"` stays one argument, also when the value contains spaces.

A value with spaces or special characters needs quotes when you set it, too. Numbers and simple words
don't.

## Where the name ends

Bash reads as many letters, digits and underscores as it can. Braces show where the name stops:

```run
item=lamp
echo "two $items"
echo "two ${item}s"
```

```output
two
two lamps
```

There's no variable `items`, and a variable that was never set is empty. That isn't an error, so typing
mistakes go unnoticed. In a script, `set -u` makes them errors.

## Change it

A new assignment replaces the value, and may use the old one. `+=` adds text to the end:

```run
path=/srv
path=$path/shop
path+=/images
echo "$path"
```

```output
/srv/shop/images
```

`b=$a` copies the value at that moment. Later changes to `a` don't reach `b`.

Every value is text, also `5`. So `+=` doesn't add numbers; that's what [`$(( ))`](/syntax/arithmetic/) is for:

```run
count=5
count+=1
echo "$count"
count=$((5 + 1))
echo "$count"
```

```output
51
6
```

## The output of a command

`$(…)` puts what a command prints into a variable:

```run
today=$(date -d '2026-03-14' +%A)
echo "It's $today"
```

```output
It's Saturday
```

See [command substitution](/syntax/command-substitution/).

## Names

Letters, digits and `_`, and no digit at the start. `Item` and `item` are two different variables. Use
lower case for your own: the names in capitals, such as `PATH`, `HOME` or `USER`, belong to the system,
and overwriting one can break your shell.

`readonly` protects a value that must not change:

```run
readonly vat=25
vat=20
```

```output
-bash: vat: readonly variable
```

`unset NAME` removes a variable.

## How long it lasts

Until the shell or the script ends. Other programs don't see it, unless you
[export](/syntax/environment-variables/) it. In a function, `local` keeps it inside.

## Usual mistakes

- **`name = Ada`** gives `name: command not found`. Remove the spaces.
- **`$name=Ada`** puts the old value in front of the `=`, and Bash looks for a command of that name:
  `Ben=Ada: command not found`. Write `name=Ada`.
- **`name=Ada Holm`** sets `name` to `Ada`, only while running a command called `Holm`. Write
  `name="Ada Holm"`.
- **`PATH=/srv/shop`** for a folder of your own. Afterwards Bash finds no commands any more, not even `ls`.
  Open a new terminal, and choose another name.
- **Single quotes.** `echo 'Hello $name'` prints the dollar sign. Use [double quotes](/syntax/quoting/).
