---
id: keep-it-together
title: Keep it together
module: your-shell
concept: "Quoting a variable that contains spaces"
introduces: [quoted variables]
reuses: [variables, quoting, mkdir, cp, cd, ls]
check: state
---

## Story

The shop has a new business customer: Nguyen Thi Lan. Every customer gets a folder with a copy of
the contract. Yesterday the new assistant tried the same for Maria da Silva. Now there are three
folders called `Maria`, `da` and `Silva`, and none of them is hers.

## Goal

Save the name `Nguyen Thi Lan` in a variable called `customer`, and use the variable to make:

- one folder `~/customers/Nguyen Thi Lan`
- in it a copy of `~/contract.txt`, also named `contract.txt`

Leave no stray folders with parts of her name behind. The three folders from yesterday can stay; the
assistant cleans them up herself.

## Hint 1

The spaces matter twice: once when you save the name, and once more each time you use the variable.
You already know what keeps a name with spaces together.

## Hint 2

Put double quotes around the value, and around the variable too: `"$customer"`. Without them, Bash
fills in the name and then splits it at the spaces. Single quotes don't help here, because they keep
Bash from filling in the value.

## Hint 3

Run these one after the other:

```sh
customer="Nguyen Thi Lan"
mkdir ~/customers/"$customer"
cp ~/contract.txt ~/customers/"$customer"
```

If an earlier attempt left folders such as `Thi` behind, `rmdir Thi` removes one. It has to be
empty: if a contract landed in it, remove that with `rm` first.

## Explanation

When Bash meets a variable without quotes, it fills in the value and then **splits the result at the
spaces**. One name becomes three arguments:

| You type | Arguments that `mkdir` gets |
|---|---|
| `mkdir $customer` | `Nguyen` and `Thi` and `Lan` |
| `mkdir "$customer"` | `Nguyen Thi Lan` |
| `mkdir '$customer'` | `$customer` |

The quotes in `customer="Nguyen Thi Lan"` are not part of the value. They only told Bash where the
value ends. (Leave them out, and Bash tries to run the second word: `Thi: command not found`.) So
the variable needs its own quotes every time you use it.

That gives a rule you can follow without thinking: **write `"$name"`, with double quotes, whenever
you use a variable.** For a value without spaces the quotes change nothing. For the one with spaces
they prevent the damage.

With `mkdir` the damage is three wrong folders. With `rm $file`, where the value is
`old prices.txt`, it would be the files `old` and `prices.txt`, if they exist. Quotes also stop a
`*` in the value from working as a wildcard.

The `~` stays outside the quotes, because inside them it is an ordinary character:
`~/customers/"$customer"`.
