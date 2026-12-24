---
title: "Default value: `${name:-value}`"
description: "Uses another value when a variable is empty or missing, stores it, or stops the script with a message."
category: Variables and expansion
keywords: [fallback, if variable is empty, if variable is unset, optional argument, required variable, ":-", ":=", ":?", ":+", "${1:-}", null coalescing]
related: [syntax/parameter-expansion, syntax/positional-parameters, syntax/strict-mode, errors/unbound-variable]
exercises: [a-sensible-default, a-name-that-isnt-set]
---

## Use something else when it's empty

```run
echo "Deploying to ${target:-staging}"
target=production
echo "Deploying to ${target:-staging}"
```

```output
Deploying to staging
Deploying to production
```

If `target` is unset or empty, the text after `:-` is used. The variable itself isn't changed.

This is how a script gets an optional argument:

```run
cat > report.sh <<'END'
#!/bin/bash
month=${1:-march}
format=${2:-csv}
echo "writing $month.$format"
END
bash report.sh
bash report.sh april
bash report.sh april pdf
```

```output
writing march.csv
writing april.csv
writing april.pdf
```

The default can contain variables and commands too: `${1:-$HOME/reports}`, `${1:-$(date +%B)}`.

## Store the default: `:=`

`${name:=value}` also gives the variable that value, for all later uses. The `:` at the beginning is a command
that does nothing; it only gives Bash a reason to look at the braces.

```run
: "${PORT:=8080}"
echo "listening on $PORT"
```

```output
listening on 8080
```

So settings can come from the environment and still have a default. It doesn't work for `$1`, `$2`, …

## Stop when it's missing: `:?`

Some values must be there. `${name:?message}` ends the script with an error if the variable is unset or
empty:

```run
cat > clean.sh <<'END'
#!/bin/bash
rm -rf "${CACHE_DIR:?is not set}/pages"
echo "cleaned"
END
bash clean.sh
```

```output
clean.sh: line 2: CACHE_DIR: is not set
```

Nothing was deleted, and `cleaned` was never printed. Without the `:?`, the command would have been
`rm -rf /pages`. Use this form wherever a variable is part of a path that you delete. At the prompt, the
command isn't run either, but your shell stays open.

## Only if there is a value: `:+`

The opposite of `:-`. It's handy for an option that should only appear when it's wanted:

```run
note=""
echo "order 1042${note:+ ($note)}"
note="gift"
echo "order 1042${note:+ ($note)}"
```

```output
order 1042
order 1042 (gift)
```

## With or without the colon

Without the colon, only an unset variable counts as missing. An empty one is taken as it is.

```run
name=""
echo "[${name:-nobody}] [${name-nobody}]"
unset name
echo "[${name:-nobody}] [${name-nobody}]"
```

```output
[nobody] []
[nobody] [nobody]
```

The form with the colon is nearly always the one you want.

## Usual mistakes

- **`${s:-2}` to get the last two characters.** That's the default value 2, so you get the whole
  text, or `2` if it's empty. Put a space before the minus: `${s: -2}`. See [strings](/syntax/string-operations/).
- **`$1:-march`** without braces is the argument followed by the text `:-march`.
- **`${target:=staging}` on a line of its own.** Bash then tries to run `staging` as a command. Put the `:` in
  front.
- **With `set -u`**, `$1` is an error when no argument was given. `${1:-}` means "empty is fine".
