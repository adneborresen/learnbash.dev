---
title: "Cannot iterate over null"
description: The path in front of [] leads to nothing. The field has another name, is somewhere else, or the server sent an error message instead of data.
category: Running commands
keywords: ["jq: error: Cannot iterate over null (null)", "Cannot iterate over string", "Cannot iterate over number", "Cannot index array with string", "Cannot index string with string", "Cannot index object with number", "Cannot index number with string", "parse error: Invalid numeric literal", "parse error: Unfinished JSON term", "parse error: Invalid string literal", "jq prints null", "curl jq error"]
related: [commands/jq, guides/jq-step-by-step, guides/read-csv-and-json, commands/curl, howto/send-json-with-curl, syntax/strict-mode]
exercises: [read-the-json, pick-from-the-json, orders-from-json]
setup: |
  printf '%s' '{"page":1,"data":{"orders":[' \
    '{"id":1001,"customer":"Ada","items":["lamp","desk"]},' \
    '{"id":1002,"customer":"Ben"}]}}' > orders.json
  printf '%s\n' '{"error":"token expired"}' > answer.json
  mkdir -p /srv/shop
  printf 'shop is open\n' > /srv/shop/index.html
  start_web_server /srv/shop 8080
---

## What it means

`[]` takes a list apart, one entry after the other. Here there is no list to take apart:

```run
jq '.orders[]' orders.json
```

```output
jq: error (at orders.json:0): Cannot iterate over null (null)
```

`null` is JSON's word for "nothing". `jq` doesn't complain about a field that isn't there. It goes on with `null`, and
only `[]` fails. So the mistake is in front of the brackets: in this file, there is no `orders` at this place. (The number
behind the file name counts the lines that `jq` had read. It helps only in a file with one object on each line.)

## Go down step by step

`keys` shows the names on one level. Start at the top, and add one name at a time:

```run
jq -c 'keys' orders.json
jq -c '.data | keys' orders.json
jq '.data.orders | length' orders.json
```

```output
["data","page"]
["orders"]
2
```

The list is inside `data`. For something small, `jq . FILE` shows the whole structure. For something big, this prints
every path that leads to a value:

```run
jq -c 'paths(scalars)' orders.json
```

```output
["page"]
["data","orders",0,"id"]
["data","orders",0,"customer"]
["data","orders",0,"items",0]
["data","orders",0,"items",1]
["data","orders",1,"id"]
["data","orders",1,"customer"]
```

Capital letters count: `.Orders` and `.orders` are two fields.

## The server sent an error instead

It worked yesterday, and the path is right? Then look at what came. Many services answer with JSON even when they refuse:

```run
jq . answer.json
```

```output
{
  "error": "token expired"
}
```

There's no `data` in it, so `.data.orders[]` ends with the same message. Normally `curl` doesn't mind status codes such
as 401 and 404. With `--fail-with-body`, it fails, and still hands on the answer. So a script can show it and stop:

```sh
if ! answer=$(curl -sS --fail-with-body "$url"); then
  echo "$answer" >&2
  exit 1
fi
jq -r '.data.orders[].id' <<< "$answer"
```

Before version 7.76, `curl` had only `-f`, which throws the answer away.

## Only some entries don't have it

Ben's order has no `items`. The first order is printed, then it stops:

```run
jq -r '.data.orders[].items[]' orders.json
```

```output
lamp
desk
jq: error (at orders.json:0): Cannot iterate over null (null)
```

If that's allowed, say what to take instead. `//` means "or, if there's nothing":

```run
jq -r '.data.orders[] | "\(.id): \(.items // [] | length)"' orders.json
```

```output
1001: 2
1002: 0
```

`[]?` leaves out everything that can't be taken apart, without a message:

```run
jq -r '.data.orders[].items[]?' orders.json
```

```output
lamp
desk
```

Use it only where a missing list is normal. A `?` behind a wrong path makes `jq` print nothing at all, and you search
longer.

## "Cannot index … with …"

The same kind of mistake: the path expects something else than what is there.

```run
jq '.data.orders.id' orders.json
```

```output
jq: error (at orders.json:0): Cannot index array with string ("id")
```

| Message | What it means |
|---|---|
| `Cannot index array with string "id"` | It's a list. Go through it: `.orders[].id`, or take one entry: `.orders[0].id` |
| `Cannot index string with string "id"` | It's a text already, so the path is one step too long. Or you go through an object with `[]` as if it were a list |
| `Cannot index object with number` | It's an object with names, not a list. `keys` shows them |
| `Cannot iterate over string` | A single value, not a list. Leave out the `[]` |

Only the newest versions of `jq` put the name in brackets, as above. `type` says what something is:

```run
jq -r '.data.orders | type' orders.json
```

```output
array
```

## "parse error: Invalid numeric literal"

Here `jq` couldn't even begin, because this isn't JSON. Nearly always it's a web page:

```run
curl -s http://localhost:8080/orders | jq .
```

```output
jq: parse error: Invalid numeric literal at line 1, column …
```

Look at the first lines without `jq`:

```run
curl -s http://localhost:8080/orders | head -n 2
```

```output
<HTML><HEAD><TITLE>404 Not Found</TITLE></HEAD>
<BODY><H1>404 Not Found</H1>
```

The address is wrong, you aren't logged in, or something in between answers with a page of its own. `curl -i` shows
the status and the kind of content as well.

Other causes are comments in the file and single quotes around names (`{'id': 1}`). For these, `jq` 1.8 says
`Invalid string literal`. `Unfinished JSON term` means that the end is missing, often because a download was cut off.

## In scripts

After these errors, `jq` ends with a status that isn't 0, usually 5. A missing field isn't an error, though: `jq` prints
the word `null`, and your script goes on with that. `-e` makes it fail:

```run
cat > first.sh <<'END'
#!/usr/bin/env bash
if ! customer=$(jq -er '.data.orders[0].customer' "$1"); then
  echo "$1: no customer in it" >&2
  exit 1
fi
echo "first order: $customer"
END
bash first.sh orders.json
bash first.sh answer.json
```

```output
first order: Ada
answer.json: no customer in it
```

## Usual mistakes

- **`curl … | jq …` without `set -o pipefail`.** When `curl` fails and prints nothing, `jq` gets nothing, prints
  nothing and ends with 0. It looks as if there were no orders.
- **No quotes around the filter.** `jq .data.orders[]` works in Bash by luck and fails in zsh with
  [`no matches found`](/errors/no-matches-found/). Always write `jq '.data.orders[]'`.
- **`curl -i … | jq`, or `curl -v … 2>&1 | jq`.** Both put other lines in front of the JSON, and `jq` calls that an
  `Invalid numeric literal`. Leave out `-i` and `2>&1`.
