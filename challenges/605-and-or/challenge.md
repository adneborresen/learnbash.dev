---
id: and-or
title: Only if it worked
module: first-scripts
concept: "Running a command only after success or failure"
introduces: ["&&", "||"]
reuses: ["$?", "#!", cp, "./"]
check: state
edit: [open-shop.sh]
---

## Story

Every morning, Mateus runs `~/open-shop.sh` to put the new prices and a banner on the website. This
morning `~/check-prices.sh` found a product without a price, and the script published the list
anyway. The banner for today's sale didn't last either: the standard one replaced it at once. Mateus
has put yesterday's website back.

## Goal

Change `~/open-shop.sh`. Its four commands are right, but they shouldn't always run:

- The new prices are copied to the website **only if** `~/check-prices.sh` succeeds. If it finds a
  mistake, `~/website/prices.txt` stays as it is.
- The standard banner is copied **only if** copying today's banner fails, because there is none
  today.

Leave the other files alone. The check runs your script on good and on bad mornings. An error
message from `cp` on a day without a banner is fine.

## Hint 1

Every command ends with an exit status: 0 for success, something else for failure. The second
command of each pair should look at the status of the first. The shell can do that for you if you
join the two commands with the right sign.

## Hint 2

`&&` between two commands means "and if that worked": the second one only runs if the first one
succeeded. `||` means "or else": the second one only runs if the first one failed. Which of your two
pairs needs which?

## Hint 3

The first pair becomes:

```sh
~/check-prices.sh && cp ~/new-prices.txt ~/website/prices.txt
```

Join the two `cp` commands for the banner the same way, with `||` between them. Then run
`./open-shop.sh` and look at the files with `cat ~/website/*`.

## Explanation

Two signs join commands and look at the exit status in between:

| | The second command runs | Read it as |
|---|---|---|
| `first && second` | only if `first` succeeded (status 0) | "and then" |
| `first \|\| second` | only if `first` failed (any other status) | "or else" |

On separate lines, or with `;` between them, both commands always run. A script doesn't stop because
one of its commands failed.

`&&` is for steps that make no sense after a failure, `||` for a plan B or a warning:

```sh
mkdir photos && cd photos
cp prices.txt /backup/ || echo "No backup made" >> problems.txt
```

Both signs are written twice. A single `|` is a pipe and a single `&` starts a command in the
background. With either of them, the second command runs no matter how the first one ends, and there
is no error message to warn you.

Be careful with all three commands in one line: `check && publish || warn` is not "if, then,
otherwise". `warn` also runs when the check was fine but `publish` itself failed. For that, and for
more than one command after a check, Bash has `if`.
