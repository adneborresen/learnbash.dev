---
title: "not a valid identifier"
description: "A variable can't have this name. Often a space around the =, a $ too many, or a dash in the name."
category: Scripts
keywords: ["export: not a valid identifier", "read: not a valid identifier", "variable name with dash", "export spaces around =", "load .env file", "invalid variable name"]
related: [syntax/variables, commands/export, commands/read, errors/command-not-found, syntax/associative-arrays]
exercises: [remember-a-value, pass-it-on]
setup: |
  printf '# settings of the shop\nSHOP_NAME="Lamps and more"\nSHOP_PORT=8080\n' > shop.env
---

## What it means

An identifier is a name, here that of a variable. It may contain letters, digits and `_`, and can't start
with a digit. The text between the marks is what Bash was given as a name:

```run
export shop-port=8080
```

```output
-bash: export: `shop-port=8080': not a valid identifier
```

A dash isn't allowed. Use `_`:

```run
export shop_port=8080
echo "$shop_port"
```

```output
8080
```

## Spaces around the =

```run
export port = 8080
```

```output
-bash: export: `=': not a valid identifier
-bash: export: `8080': not a valid identifier
```

`export` got three names: `port`, `=` and `8080`. There may be no space on either side:
`export port=8080`. Without `export`, the same mistake gives `port: command not found`.

A value with spaces needs quotes, otherwise the second word is taken for another name.
`export shop=Lamps and more` says nothing at all, and `shop` is only `Lamps`. Write
`export shop='Lamps and more'`.

## A $ too many

`$` gets the value. When you set, read or remove a variable, you want its name, without `$`:

```run
city='New York'
read -r "$city" <<< 'Boston'
```

```output
-bash: read: `New York': not a valid identifier
```

```run
read -r city <<< 'Boston'
echo "$city"
```

```output
Boston
```

The same goes for `export`, `unset`, `local` and `for`: it's `for file in *`, not `for $file in *`.

If the value happens to be a possible name, such as `Paris`, there is no message: `read` then sets a
variable called `Paris`. So look for a `$` in these places even when nothing complains.

## A file with settings

A common way to load settings from a file is this one, and it breaks on comments and spaces:

```run
export $(cat shop.env)
```

```output
-bash: export: `#': not a valid identifier
-bash: export: `more"': not a valid identifier
```

The words of the comment became names, and the shop's name was cut into pieces. Let Bash read the file
itself. `set -a` exports everything that is set until `set +a`:

```run
set -a
source ./shop.env
set +a
echo "$SHOP_NAME on port $SHOP_PORT"
```

```output
Lamps and more on port 8080
```

`source` runs the file as Bash code, so only do this with files you trust. If its lines end with `\r`,
because it was written on Windows, remove them first: `sed -i 's/\r$//' shop.env`.

## A name that's put together

If the name is only known while the script runs, a list with words as keys is better than a new variable
for each. Its keys can be anything:

```run
declare -A stock
stock[desk-lamp]=12
echo "${stock[desk-lamp]}"
```

```output
12
```

## Usual mistakes

- **`2nd_try=5`** starts with a digit. Bash doesn't see an assignment there and looks for a command:
  `2nd_try=5: command not found`.
- **Letters such as `ä` or `é`.** Only the letters a to z and A to Z are allowed.
- **Names from other languages.** `export max.size=5` isn't possible. Programs that need such a name can
  get it from `env 'max.size=5' PROGRAM`.
