---
id: greet-by-name
title: Tell it what to do
module: first-scripts
concept: "Arguments: the words after a command"
introduces: ["$1"]
reuses: ["#!", echo, quoting, quoted variables, chmod, "./"]
check: state
edit: [welcome.sh]
---

## Story

Every new customer gets a welcome line at the top of their first invoice. The shop's script
`~/welcome.sh` prints one, but only ever for Sam from Bergen. Someone has been editing the script
before every invoice.

## Goal

Change `~/welcome.sh` so that the name and the city are given when you run it. The first word after
the command is the name, the second the city:

```sh
./welcome.sh Priya Lisbon
```

must print exactly

```
Welcome, Priya! Your order ships to Lisbon.
```

It must also work for a name or city with spaces, such as `./welcome.sh "Ada Lovelace" "New York"`.

Edit the file with `nano ~/welcome.sh`, or with the editor above the terminal.

## Hint 1

The words you type after a command are its arguments. You have given arguments to `cp` and `grep`
all along; your own script receives them too.

## Hint 2

Inside a script, `$1` is the first argument and `$2` the second. Use them where the fixed name and
city are now.

## Hint 3

The line should become:

```sh
echo "Welcome, $1! Your order ships to $2."
```

Keep the double quotes, save the file, then try `./welcome.sh Priya Lisbon`.

## Explanation

The words after a script's name are its **arguments**. Bash puts them in numbered variables:
**`$1`** is the first, **`$2`** the second, and so on. (`$0` is the name the script was started
with. From the tenth on you need braces: `${10}`.)

Who decides where one argument ends and the next begins? The shell you type the command in, before
the script even starts. That's why a name with a space needs quotes there:

```sh
./welcome.sh Ada Lovelace London     # $1 is Ada, $2 is Lovelace
./welcome.sh "Ada Lovelace" London   # $1 is Ada Lovelace, $2 is London
```

An argument you don't give is simply empty: `./welcome.sh Priya` prints
`Welcome, Priya! Your order ships to .` without any error. Part 9 shows how a script can check its
arguments first.

Now one script does the work of many, and nobody has to edit it between two invoices.
