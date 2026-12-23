---
id: read-the-json
title: Read the JSON
module: servers
concept: "Picking one value out of JSON by its path"
introduces: [jq]
reuses: [curl, "|", less]
check: answer
answer_label: "Pick-up code"
expected_answer: "K7/22/B"
---

## Story

Olga Lindqvist in Uppsala has been waiting for her blanket for a week. The courier has left it at a
kiosk, and she can collect it there if she has the pick-up code. She has deleted the message with the
code.

The courier's server knows everything about the parcel. It answers at `http://parcels.test/7315.json`,
and it answers in **JSON**. That is a way of writing data that programs of all kinds can read. People
manage too, if somebody puts it in order first.

## Goal

Find the code with which Olga can **pick up** her parcel now, and enter it exactly as it should be in
her message.

Ask the server with `curl` first and have a look at the answer. There are thirty codes in it. The right
one has a clear place: it belongs to the part called `pickup`.

## Hint 1

JSON is built like folders. In `{ }` there are names with a value behind each, and a value can be
another pair of `{ }` with more names in it. All of it is on one line here. A program that knows JSON
could show one name per line, or go straight to the one you want.

## Hint 2

The program is `jq`. It reads JSON, so you can put it behind a pipe. `jq .` shows everything, neatly
indented. Instead of the dot alone, you can give it a path, such as `.receiver.city`: a dot before each
name, from the outside to the inside.

The result has quotes around it, because that is how JSON writes text. The option `-r` ("raw") leaves
them out.

## Hint 3

Run:

```sh
curl -s http://parcels.test/7315.json | jq -r .pickup.code
```

## Explanation

JSON has only a few building blocks:

| Written as | Is |
|---|---|
| `{"name": "Olga", "city": "Uppsala"}` | an object: names with values |
| `["red", "blue"]` | a list |
| `"text"`, `41`, `true`, `false`, `null` | single values; `null` stands for "nothing" |

They can contain each other, as deep as needed. Line breaks and spaces between them mean nothing, so
most servers leave them out to save space.

**`jq`** takes such data apart. What you give it is called a filter:

| Filter | Gives |
|---|---|
| `.` | everything, indented and in colour |
| `.state` | the value of `state` |
| `.pickup.code` | the value of `code` inside `pickup` |
| `.events[0]` | the first entry of the list `events`; counting begins at 0 |
| `.events[-1].place` | the place of the last entry |

As soon as there are brackets or spaces in a filter, put it in single quotes: `jq '.events[0]'`. Those
signs mean something to the shell, too.

Without `-r` the result is JSON again: `"K7/22/B"`, with quotes. That's right if another program that
reads JSON comes next. For a message, a variable or a file name you want the text itself, so use `-r`:

```sh
code=$(curl -s http://parcels.test/7315.json | jq -r .pickup.code)
```

**Why not `grep`?** The whole answer is one line, so `grep code` finds all of it. And even if you cut
the value out by hand, it isn't always what it seems. In the raw answer it says `K7\/22\/B`, because
JSON may write a `/` as `\/`. A quote inside a text is written `\"`. `jq` knows these rules and gives
you the real text.

If you misspell a name, there is no error. `jq .pickup.kode` prints `null`, and `jq -r` prints the word
`null` too. If you see it where you expected a value, look at the path. An error like
`parse error: Invalid numeric literal` means that the input wasn't JSON at all. Often it is an error
page, so look at the answer without `jq`.
