---
title: "readonly variable"
description: This variable can't be changed. Bash protects a few of its own, such as UID, and scripts can protect theirs.
category: Scripts
keywords: ["UID: readonly variable", "cannot unset: readonly variable", "read-only variable", "is read only", "declare -r", "constant in bash", "remove readonly"]
related: [commands/declare, syntax/variables, syntax/special-variables, syntax/local-variables]
exercises: [remember-a-value, function-inputs]
---

## What it means

```run
UID=0
```

```output
-bash: UID: readonly variable
```

`UID` is the number of your user, and Bash sets it itself. You can read it, but not change it. The value
stays as it was. In `sh` on Debian and Ubuntu, the message for a protected variable is `is read only`, in
zsh `read-only variable`.

## A name that belongs to Bash

If you only wanted a variable of your own, take another name. These are protected:

| Name | Contains |
|---|---|
| `UID`, `EUID` | The number of your user |
| `PPID` | The process id of the program that started this shell |
| `BASHOPTS`, `SHELLOPTS` | The options that are switched on |
| `BASH_VERSINFO` | The version of Bash, as a list |

Names in lower case never collide with them. That's why your own variables are best written `uid` or
`user_id`.

A script that is meant to run as another user can't get there by changing `UID`. Start it with
`sudo -u USER`.

## A variable that a script protected

`readonly` or `declare -r` turns a variable into a constant. `readonly -p` lists all of them:

```run
readonly shop_port=8080
shop_port=9000
echo "$shop_port"
readonly -p | grep shop
```

```output
-bash: shop_port: readonly variable
8080
declare -r shop_port="8080"
```

There is no way back in the same shell, not even with `unset`:

```run
unset shop_port
```

```output
-bash: unset: shop_port: cannot unset: readonly variable
```

In a terminal, open a new one: it starts without the variable. Programs that you start don't inherit the
protection either, only the value if it's exported.

## It appears when a file is read twice

If a file with constants is read with `source` a second time, each line fails:

```run
cat > settings.sh <<'END'
readonly max_items=50
END
source ./settings.sh
source ./settings.sh
```

```output
-bash: max_items: readonly variable
```

Set the variable only if it's missing:

```run
cat > settings.sh <<'END'
if [ -z "${max_items:-}" ]; then
  readonly max_items=50
fi
END
source ./settings.sh && echo "limit: $max_items"
```

```output
limit: 50
```

## In a function

`local` can't hide a constant of the script either:

```run
cat > price.sh <<'END'
#!/bin/bash
readonly tax=20
total() {
  local tax=7
  echo "$1 plus $tax%"
}
total 100
END
bash price.sh
```

```output
price.sh: line 4: local: tax: readonly variable
100 plus 20%
```

The function goes on with the value of the constant. Give the local variable another name.

## Usual mistakes

- **Overlooking it.** Bash gives up the line, and with it the whole loop or function that it's in. After
  that the script goes on, with the old value. With `set -e` it ends here.
- **`readonly result=$(command)`** hides whether the command failed. Write two lines:
  `result=$(command) || exit 1`, then `readonly result`.
