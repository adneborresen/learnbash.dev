---
title: "Regular expressions: `[[ $text =~ pattern ]]`"
description: Check a text against a regular expression in Bash, and take out the parts that matched.
category: Tests and decisions
keywords: [regex, "=~", BASH_REMATCH, validate input, pattern match, extract number, check if number, capture group, validate ip address, validate email address]
related: [syntax/compare-strings, guides/regular-expressions, syntax/case, commands/grep, guides/wildcards-and-regular-expressions, syntax/parameter-expansion]
exercises: [any-digit, how-many-times, temperature, password-check]
---

## Check the form of a text

```run
order=A-1042

if [[ $order =~ ^[A-Z]-[0-9]+$ ]]; then
  echo "looks like an order number"
fi
```

```output
looks like an order number
```

The pattern is an extended regular expression, as in `grep -E`:

| Part | Means |
|---|---|
| `^` and `$` | the start and the end of the text |
| `.` | any character |
| `[A-Z]`, `[0-9]` | one capital letter, one digit |
| `+`, `*`, `?` | the thing before it once or more, any number of times, at most once |
| `{4}` | the thing before it exactly four times |
| `(jpg\|png)` | one or the other |
| `\.` | a real dot |

Without `^` and `$`, it's enough that the pattern occurs *somewhere*. When you check input, you nearly always
want both.

```run
[[ "call 118 now" =~ [0-9]+ ]] && echo "contains a number"
[[ "call 118 now" =~ ^[0-9]+$ ]] || echo "but isn't one"
```

```output
contains a number
but isn't one
```

The [tester for regular expressions](/regex/) shows what a pattern finds, and what each part of it means.

## Take out the parts

After a match, the array `BASH_REMATCH` holds what was found: the whole match in element 0, and what each
pair of round brackets matched in 1, 2 and so on.

```run
line='08:14 ERROR payment: card refused'
if [[ $line =~ ^([0-9:]+)\ ERROR\ ([a-z]+): ]]; then
  echo "time: ${BASH_REMATCH[1]}"
  echo "part: ${BASH_REMATCH[2]}"
fi
```

```output
time: 08:14
part: payment
```

The next `=~` overwrites the array, so copy what you need.

## Keep the pattern in a variable

Spaces and some other characters need a backslash in the pattern, as above, which is hard to read. Put the
pattern into a variable, in single quotes, and use the variable **without** quotes:

```run
date='2026-05-12'
pattern='^([0-9]{4})-([0-9]{2})-([0-9]{2})$'
if [[ $date =~ $pattern ]]; then
  echo "${BASH_REMATCH[3]}.${BASH_REMATCH[2]}.${BASH_REMATCH[1]}"
fi
```

```output
12.05.2026
```

With quotes, it would be plain text and no longer a pattern:

```run
[[ $date =~ "$pattern" ]] || echo "no match"
```

```output
no match
```

That's useful for a part that should be taken literally: `[[ $line =~ ^"$start" ]]`.

## An IP address, an email address

A pattern alone can't say that each part of an address goes only up to 255. So take the parts out and compare them:

```run
is_ipv4() {
  local part number='(0|[1-9][0-9]{0,2})'
  [[ $1 =~ ^$number\.$number\.$number\.$number$ ]] || return 1
  for part in "${BASH_REMATCH[@]:1}"; do
    ((part <= 255)) || return 1
  done
}
for address in 192.168.1.20 192.168.1.300 10.0.0 010.0.0.1; do
  if is_ipv4 "$address"; then echo "$address: yes"; else echo "$address: no"; fi
done
```

```output
192.168.1.20: yes
192.168.1.300: no
10.0.0: no
010.0.0.1: no
```

`(0|[1-9][0-9]{0,2})` refuses a zero in front: `ping` reads `010.0.0.1` as `8.0.0.1`. And don't let `ping` do the check, because it takes `10.0.0` for
`10.0.0.0`.

For an email address, look only for the obvious: something, an `@`, something with a dot. The full rules are much longer, and only a mail that
arrives proves that the address exists.

```run
email='^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'
[[ "ada@example.com" =~ $email ]] && echo "looks right"
[[ "ada@example" =~ $email ]] || echo "something is missing"
```

```output
looks right
something is missing
```

## When you don't need it

- **Contains, starts with, ends with**: `[[ $file == *.csv ]]` does it. See
  [Compare text](/syntax/compare-strings/).
- **Many lines**: `grep -E` searches a whole file at once, much faster than a loop with `=~`.

## Usual mistakes

- **Quotes around the pattern.** `[[ $order =~ "^[A-Z]" ]]` looks for these very characters.
- **A wildcard instead of a regular expression.** `[[ $file =~ *.csv ]]` is always false, because `*.csv` isn't a
  valid pattern. `*` means "the thing before it, any number of times", so "anything" is `.*`.
- **`\d` for a digit** comes from other languages. `[[ $order =~ \d ]]` looks for the letter `d`. With the pattern in a
  variable, it depends on the system: on this machine it finds digits, on Ubuntu the letter. Write `[0-9]` or
  `[[:digit:]]`.
- **`[ $a =~ $b ]`** gives `binary operator expected`. Only `[[ ]]` knows `=~`.
- **Upper and lower case** count. After `shopt -s nocasematch`, they don't, also for `==` and `case`.
