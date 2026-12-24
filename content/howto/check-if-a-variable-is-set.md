---
title: How do I check whether a variable is set?
description: Test in Bash whether a variable has a value, is empty or was never set, also in scripts that use set -u.
category: Text and variables
keywords: [variable is empty, variable exists, is variable defined, unset variable, "-z", "-n", "-v", "${var+x}", null or not set, required environment variable]
related: [syntax/default-values, syntax/compare-strings, errors/unbound-variable, syntax/environment-variables, howto/read-a-settings-file]
exercises: [a-name-that-isnt-set, a-sensible-default]
---

```sh
if [[ -z ${API_KEY:-} ]]; then
  echo "API_KEY is missing" >&2
  exit 1
fi
```

`-z` is true for an empty text. A variable that was never set counts as empty too, and for most scripts that's
right: an empty key is as useless as none. The opposite of `-z` is `-n`.

```run
cat > deploy.sh <<'END'
#!/bin/bash
if [[ -z ${API_KEY:-} ]]; then
  echo "API_KEY is missing" >&2
  exit 1
fi
echo "deploying"
END
bash deploy.sh
API_KEY= bash deploy.sh
API_KEY=k42 bash deploy.sh
```

```output
API_KEY is missing
API_KEY is missing
deploying
```

The `:-` puts an empty text in the place of a missing variable. It's only needed with `set -u`, where a plain
`$API_KEY` would end the script with [`unbound variable`](/errors/unbound-variable/).

If the script should stop with a message, or go on with another value, you don't need an `if`:
`${API_KEY:?is missing}` and `${PORT:-8080}` do it. See [default values](/syntax/default-values/).

## When empty is a valid value

`-v` asks whether the variable exists at all. After it comes the name, without `$`:

```run
note=""
[[ -v note ]] && echo "note is set"
[[ -v phone ]] || echo "phone isn't set"
```

```output
note is set
phone isn't set
```

`-v` needs Bash 4.2. For `sh` and for the old Bash on a Mac, write `[ -n "${note+x}" ]`: `${note+x}` is `x` if
`note` is set, even to nothing.

## An argument, a list, an entry in a table

- **Arguments of a script**: `$#` is their number, so `(( $# == 0 ))` means that none were given.
- **A list**: `(( ${#items[@]} == 0 ))` is true if it has no elements. `[[ -v items ]]` only asks about element 0.
- **An entry of an [associative array](/syntax/associative-arrays/)**: `[[ -v price[lamp] ]]`, from Bash 4.3 on.

## Usual mistakes

- **`[ -n $API_KEY ]` without quotes is true for an empty variable too.** Then only `[ -n ]` is left. That asks
  whether the text `-n` is empty, and it isn't. Write `[ -n "$API_KEY" ]` or use `[[ ]]`.
- **`[[ -v $API_KEY ]]`** asks for a variable that is called like the *value*. No `$` after `-v`.
- **It's set in the terminal, but missing in the script.** Programs you start only see
  [exported](/syntax/environment-variables/) variables: `export API_KEY=k42`.
