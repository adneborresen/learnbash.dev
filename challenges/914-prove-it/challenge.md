---
id: prove-it
title: Prove it works
module: robust-scripts
concept: "Loading functions with source, and testing them"
introduces: ["source"]
reuses: [functions, "$( )", "[[ ]]", "(( ))", local, exit, ">&2", "$1", chmod]
check: state
edit: [test-discount.sh, discount.sh]
---

## Story

The function `discount` in `~/discount.sh` says how much discount a customer gets. The web shop and the
till both use it. It has been "repaired" twice this month, each time in a hurry, and after each repair
something else was wrong. Zanele wants a script that can tell within a second whether the function is
right.

## Goal

This is what the function should print:

| Pieces | 1 to 9 | 10 to 49 | 50 or more |
|---|---|---|---|
| Discount in percent | `0` | `5` | `10` |

1. Write the script `~/test-discount.sh`, so that you can start it with `./test-discount.sh`. It loads
   `~/discount.sh`, calls the function with several quantities and compares the results with this table.
   - If all are right, it prints `All tests passed` and ends with status 0.
   - If any of them is wrong, it says which on the error output, and ends with status 1. It doesn't
     print `All tests passed` then.
2. The function has a mistake in it. Let your test find it, then repair `~/discount.sh`.

The check will also give your test some broken versions of `discount.sh`. A good test notices each of
them. So choose your quantities where mistakes are likely.

## Hint 1

`~/discount.sh` contains nothing but a function. If you run it, a new Bash learns the function and ends
right away, and your script knows nothing about it. The function has to be loaded into the Bash that runs
your test. As for the quantities: when somebody gets a comparison wrong, for which numbers does it show?

## Hint 2

`source FILE` reads a file as if its lines stood in your script. After that you can call
`discount 10`, and `$(discount 10)` is its answer. Test both sides of each limit: 9 and 10, 49 and 50.
One wrong result must be remembered until the end, as in the release check.

## Hint 3

A function saves you from writing the comparison six times:

```sh
source ~/discount.sh
failed=0
check() {
  local result
  result=$(discount "$1")
  if [[ $result != "$2" ]]; then
    echo "$1 pieces: expected $2, got $result" >&2
    failed=1
  fi
}
check 9 0
check 10 5
```

Add more calls of `check`. At the end, `exit 1` if `failed` is 1, and print `All tests passed` otherwise.
When the test complains, compare `>` with `>=` in `~/discount.sh`.

## Explanation

**`source FILE`** runs the commands of a file in the shell you are in, instead of starting a new Bash for
it. What the file sets is still there afterwards:

| | Runs in | Functions and variables afterwards |
|---|---|---|
| `./discount.sh`, `bash discount.sh` | a new Bash | gone when it ends |
| `source ~/discount.sh` | this Bash | stay |

You can also write a dot: `. ~/discount.sh`. After changing `~/.bashrc`, `source ~/.bashrc` loads it
without opening a new terminal. Give the path with a folder in it, such as `~/…` or `./…`: for a bare
name, `source` first searches the folders in `PATH`. And only load files you trust, for an `exit` in one
ends your shell as well.

So a function in a file of its own can be used by many scripts, and be tested without any of them.

What makes a good test:

- **It can fail.** A script that prints all results and then `All tests passed` tests nothing. Break the
  function on purpose, once, and see whether the test complains.
- **It tries the limits.** 1, 20 and 200 were right all the time. Mistakes sit at 9 and 10, 49 and 50.
- **It expects what is right, not what comes out.** Somebody who writes `check 50 5` because the function
  says so has a test that protects the mistake.
- **It says what is wrong**, and its exit status lets other scripts use it:
  `./test-discount.sh && ./publish.sh`.

Run it after every change, however small. The third repair in a hurry is no longer a risk.

If you want to load a script that also does something when it runs, put that part between these lines. It
is then skipped when the file is loaded:

```sh
if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  main "$@"
fi
```
