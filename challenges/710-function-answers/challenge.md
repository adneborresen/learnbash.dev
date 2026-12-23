---
id: function-answers
title: What a function answers
module: loops-functions
concept: "Two kinds of answers: text with echo, yes or no with return"
introduces: [return]
reuses: [functions, local, if, "$?", "$( )", echo, grep]
check: state
edit: [freight.sh]
other_ways:
  status-of-the-last-command: "Each function is one line. What `cut` prints is the price, and the status of `grep` is the yes or no. `grep -q` finds without printing."
---

## Story

`~/freight.sh` says what it costs to send a pallet to another country, and whether the parcel desk
has to add customs papers. Ingrid wrote it. She used to work with another language, where functions
`return` their results. For France the price is right:

```
$ ./freight.sh France
A pallet to France costs 120 EUR.
no
Add the customs papers.
```

But France needs no customs papers. And a pallet to Japan, for 640 EUR in the list, costs only
128 EUR according to the script. Two of those have already been sold.

## Goal

Repair `~/freight.sh`, so that it gives the right answer for every country in `~/freight.txt`:

```
$ ./freight.sh Japan
A pallet to Japan costs 640 EUR.
Add the customs papers.
$ ./freight.sh France
A pallet to France costs 120 EUR.
```

The two functions should answer like this:

- `price_to COUNTRY` **prints** the price, and nothing else.
- `needs_customs COUNTRY` prints nothing. It answers with its **exit status**: 0 for yes, 1 for no.
  The `if` at the end of the script is right as it is.

Leave `~/freight.txt` as it is. Its lines have the fields country, price and customs.

## Hint 1

Read the script, then look at the two functions one at a time. One result is a number that may be as
large as it likes. The other is a yes or a no. You know a place for each: what a command prints, and
its exit status. The script has them the wrong way round.

## Hint 2

`return NUMBER` ends a function and sets its exit status. An exit status can only be from 0 to 255,
and 0 means yes. That's good for `needs_customs`, but not for prices.

A function's output can be used like that of any command. `echo` prints it, and `$( )` picks it up.

## Hint 3

Text goes out with `echo` and is picked up with `$( )`:

```sh
  echo "$price"          # in price_to, in place of return
price=$(price_to "$1")   # below, in place of the two lines
```

In `needs_customs`, `echo "yes"` becomes `return 0` and `echo "no"` becomes `return 1`.

## Explanation

A function answers in the same two ways as every command:

| Answer | The function | Where it's used |
|---|---|---|
| **Text or a number** | prints it: `echo "$price"` | `price=$(price_to Japan)` |
| **Yes or no** | sets its exit status: `return 0` or `return 1` | `if needs_customs Japan; then` |

**`return`** ends the function at once, as `exit` ends the script. In most other languages it hands
back a value. In Bash it only sets the exit status, and that is a number from 0 to 255. Anything
larger starts again at 0: 640 becomes 128, and 256 would become 0. No error message tells you. France
was right only because 120 is small enough. `return "yes"` does give a message:
`numeric argument required`.

Zero for "yes" looks odd at first. It's the same rule as everywhere in the shell: 0 means that all
is well.

And why did every country need customs papers? `if` doesn't read what a command prints. It looks at
the exit status, and `needs_customs` had none of its own. Without `return`, a function ends with the
status of its last command. That was `echo "no"`, which printed its word perfectly well. So the
answer was always yes, and the word `no` landed on the screen.

The same rule makes many functions very short. `grep` already answers with 0 or 1, so this is all
you need:

```sh
needs_customs() {
  grep "^$1;.*;customs$" ~/freight.txt > /dev/null
}
```

Everything that a function prints ends up in `$( )`, also a message such as `Looking up the price`.
Send messages for people to the error output with `>&2`. And don't use `exit` in place of `return`:
it ends the whole script.
