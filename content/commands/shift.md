---
title: shift
description: Drops the first argument of a script or function, so that $2 becomes $1.
category: Shell built-ins
keywords: [next argument, process arguments, loop over arguments, remove first argument]
usage: shift [NUM]
options: []
related: [syntax/positional-parameters, commands/getopts, guides/command-line-options, commands/set]
exercises: [every-argument, options-like-the-pros, args-parser]
setup: |
  cat > pack.sh <<'EOF'
  #!/bin/bash
  box=$1
  shift
  echo "$box gets $# items:"
  printf -- '- %s\n' "$@"
  EOF
  cat > order.sh <<'EOF'
  #!/bin/bash
  express=no
  while [[ $1 == -* ]]; do
    case $1 in
      --express) express=yes; shift ;;
      --to)      city=$2; shift 2 ;;
      *)         echo "unknown option: $1" >&2; exit 2 ;;
    esac
  done
  echo "to $city, express: $express, items: $*"
  EOF
  chmod +x pack.sh order.sh
---

## Take the first argument, keep the rest

`shift` throws `$1` away and moves the others one place down:

```run
set -- desk lamp chair
echo "$1, $# in total"
shift
echo "$1, $# in total"
```

```output
desk, 3 in total
lamp, 2 in total
```

That's useful when the first argument is special and all others are a list. After `shift`, `"$@"` is exactly
the list:

```run
cat pack.sh
./pack.sh "box 7" "desk lamp" pen
```

```output
#!/bin/bash
box=$1
shift
echo "$box gets $# items:"
printf -- '- %s\n' "$@"
box 7 gets 2 items:
- desk lamp
- pen
```

Save `$1` in a variable first. After `shift` it's gone.

## Go through options

An option without a value takes one `shift`, an option with a value `shift 2`:

```run
cat order.sh
./order.sh --to Leeds --express lamp pen
```

```output
#!/bin/bash
express=no
while [[ $1 == -* ]]; do
  case $1 in
    --express) express=yes; shift ;;
    --to)      city=$2; shift 2 ;;
    *)         echo "unknown option: $1" >&2; exit 2 ;;
  esac
done
echo "to $city, express: $express, items: $*"
to Leeds, express: yes, items: lamp pen
```

For one-letter options such as `-v` and `-o FILE`, [`getopts`](/commands/getopts/) does this work for you.

## When there's nothing left

`shift` fails (exit status 1) when there are fewer arguments than it should drop, and then drops none:

```run
set -- lamp
shift 2; echo "exit status $?, still $# argument"
```

```output
exit status 1, still 1 argument
```

A loop that relies on `shift 2` to get to the end can therefore run for ever: here, `./order.sh --to` would.
Check that the value is there: `[[ $# -ge 2 ]] || exit 2`.

## Usual mistakes

- **`$0` doesn't change.** It's the script's name, not an argument.
- **In a function, `shift` moves the function's arguments**, not those of the script.
- **A `for` loop needs no `shift`.** `for item in "$@"; do …; done` goes through all arguments and leaves them
  in place.
