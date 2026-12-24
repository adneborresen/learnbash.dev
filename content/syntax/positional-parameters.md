---
title: "Arguments: `$1`, `$2` and `\"$@\"`"
description: What stands after the name of a script or function when it's called. The script reads it as $1, $2 and so on.
category: Variables and expansion
keywords: [script arguments, command-line arguments, parameters, pass a value to a script, dollar one, "$@", "$#", "$*", all arguments, positional parameters]
related: [commands/shift, syntax/default-values, syntax/getopts, syntax/functions, guides/command-line-options, guides/your-first-script]
exercises: [greet-by-name, every-argument, how-do-i-use-this]
setup: |
  touch lamp.png 'desk lamp.png'
---

## Read them

The words after the script's name are its arguments. The first is `$1`, the second `$2`.

```run
cat > label.sh <<'END'
#!/bin/bash
echo "To:    $1"
echo "City:  $2"
END
bash label.sh "Ada Holm" Oslo
```

```output
To:    Ada Holm
City:  Oslo
```

The quotes in the call make `Ada Holm` one argument. Without them, `$1` would be `Ada` and `$2` would be
`Holm`.

An argument that wasn't given is empty. Give the variables a proper name at the top of the script, and a
[default value](/syntax/default-values/) if there's a sensible one:

```sh
customer=$1
city=${2:-Oslo}
```

## All of them: `"$@"`

`"$@"` stands for all arguments, however many there are, each as a word of its own. This is how a script works
with any number of files:

```run
cat > check.sh <<'END'
#!/bin/bash
echo "$# files"
for file in "$@"; do
  echo "checking $file"
done
END
bash check.sh *.png
```

```output
2 files
checking desk lamp.png
checking lamp.png
```

`$#` is the number of arguments, and `"${@: -1}"` is the last one. Bash replaces `*.png` before the script
starts, so the script gets the names, not the star.

## Pass them on

A script that only adds something to another command hands everything over with `"$@"`:

```run
cat > longlist.sh <<'END'
#!/bin/bash
printf '%s\n' "Pictures:" "$@"
END
bash longlist.sh "desk lamp.png" lamp.png
```

```output
Pictures:
desk lamp.png
lamp.png
```

The quotes matter. Without them, names with spaces fall apart. `"$*"`, with a star, makes one single
argument of everything; use it only inside a message.

## Check them first

```run
cat > publish.sh <<'END'
#!/bin/bash
if (($# != 1)); then
  echo "Usage: $0 FOLDER" >&2
  exit 2
fi
echo "publishing $1"
END
bash publish.sh
bash publish.sh site
```

```output
Usage: publish.sh FOLDER
publishing site
```

Such a message goes to the error output (`>&2`), and 2 is the usual exit status for a wrong call.

## Take the first ones away

[`shift`](/commands/shift/) removes `$1`, and all others move up by one. So the first argument can mean something
else than the rest:

```run
cat > send.sh <<'END'
#!/bin/bash
to=$1
shift
echo "sending $# files to $to: $*"
END
bash send.sh warehouse a.csv b.csv
```

```output
sending 2 files to warehouse: a.csv b.csv
```

For options such as `-v` or `-o FILE`, use [`getopts`](/syntax/getopts/).

## Functions have their own

In a function, `$1` is the function's first argument, not the script's:

```run
greet() { echo "Hello $1"; }
greet Ada
```

```output
Hello Ada
```

If a function needs the script's arguments, pass them on: `main "$@"`.

## Usual mistakes

- **`$10`** is `$1` followed by a 0. From the tenth on, braces are needed: `${10}`.
- **`$@` or `$*` without quotes** splits every name at its spaces.
- **`$1` in single quotes** isn't replaced. In `awk '{ print $1 }'` that's right, because the `$1` belongs to
  awk. To give awk a value from the script, use `awk -v name="$1" '…'`.
