---
title: How do I catch an error, like try and catch?
description: "Bash has no try and catch. What does the same: if, || and a function that stops at the first error, how to keep the error message, and cleaning up in every case."
category: Inside a script
keywords: [try catch, try except, error handling, handle errors, catch error message, exception, throw error, on error do something, finally, capture stdout and stderr in different variables]
related: [syntax/if, syntax/and-or, syntax/exit-status, syntax/trap, guides/strict-mode, howto/try-again-when-it-fails, howto/send-a-message-when-it-fails]
exercises: [failure-in-the-middle, clean-up-after-yourself, stop-at-the-first-error]
setup: |
  mkdir -p shop/new
  printf 'apples 4\npears 5\n' > shop/new/prices.txt
---

```sh
if ! cp prices.txt /srv/shop/; then
  echo "The prices could not be copied" >&2
  exit 1
fi
```

Bash has no `try` and no exceptions. Every command reports with its [exit status](/syntax/exit-status/) whether it worked, and `if`
looks at it. `!` turns the answer round: the part after `then` is your "catch".

If there's only one thing to do, `||` is shorter. It means "if that failed":

```run
cp shop/old/prices.txt . || echo "No old prices. Going on without them."
```

```output
cp: cannot stat 'shop/old/prices.txt': No such file or directory
No old prices. Going on without them.
```

## Several commands in one "try"

Put them into a function, joined with `&&`. The function stops at the first command that fails, and its exit status says so:

```run
publish() {
  mkdir -p shop/live &&
    cp shop/new/prices.txt shop/live/ &&
    cp shop/new/index.html shop/live/ &&
    echo "published"
}

if ! publish; then
  echo "Something went wrong. The shop stays closed."
fi
```

```output
cp: cannot stat 'shop/new/index.html': No such file or directory
Something went wrong. The shop stays closed.
```

**Don't use `set -e` for this.** Bash ignores it in everything that stands after `if` or before `||`, also inside the function:

```run
try() {
  set -e
  cp shop/new/index.html shop/live/
  echo "This line should not appear"
}
if ( try 2> /dev/null ); then echo "Bash thinks that all is well"; fi
```

```output
This line should not appear
Bash thinks that all is well
```

## Keep the error message

`2>&1` sends the message the same way as the output, so `$( )` catches it:

```run
if ! message=$(cp shop/new/index.html shop/live/ 2>&1); then
  echo "Failed, because: $message"
fi
```

```output
Failed, because: cp: cannot stat 'shop/new/index.html': No such file or directory
```

If the command also prints a result, both end up in one variable. To get them in two, let the messages go through a file:

```run
errors=$(mktemp)
result=$(sort shop/new/prices.txt shop/new/more.txt 2> "$errors")
status=$?
message=$(< "$errors")
rm "$errors"
echo "result: $result"
echo "message: $message"
echo "exit status: $status"
```

```output
result: 
message: sort: cannot read: shop/new/more.txt: No such file or directory
exit status: 2
```

Take `$?` right after the command. After the next line, it belongs to that one.

## Different errors, different answers

Many commands use several numbers. For `grep`, 1 means "nothing found" and 2 a real error. Keep the number at once, because the next
command overwrites it:

```run
status=0
grep plums shop/new/prices.txt || status=$?
case $status in
  0) echo "We have plums" ;;
  1) echo "No plums" ;;
  *) echo "The list can't be read" ;;
esac
```

```output
No plums
```

## "Finally": clean up in every case

A [trap](/syntax/trap/) on `EXIT` runs when the script ends, with an error or without:

```run
cat > job.sh <<'END'
#!/usr/bin/env bash
work=$(mktemp -d)
trap 'rm -rf "$work"; echo "cleaned up"' EXIT
cp /no/such/file "$work" || exit 1
echo "done"
END
bash job.sh
echo "exit status: $?"
```

```output
cp: cannot stat '/no/such/file': No such file or directory
cleaned up
exit status: 1
```

## Usual mistakes

- **`command || echo "failed"; exit 1`** always exits: the `;` ends the `||`. Use `if`, or braces:
  `command || { echo "failed" >&2; exit 1; }`.
- **`a && b || c` as "try a, then b, else c".** `c` also runs when `a` worked and `b` failed.
- **`local result=$(command)`** hides the error, because `local` itself worked. Write `local result` first, and then
  `result=$(command) || return 1`.
- **Hiding everything with `2> /dev/null`.** Then nobody learns why it failed. Print the message, or write it to a log.
