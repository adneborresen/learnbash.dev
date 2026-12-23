---
id: status-codes
title: Status codes
kind: drill
level: Easy
topics: [text, pipes, awk]
check: state
---

## Task

Every line of `~/access.log` is one request to the web server. After the request in quotes come the
status code and the size of the answer in bytes:

```
203.0.113.7 - - [14/Dec/2026:23:48:12 +0100] "GET /cart HTTP/1.1" 200 5120
```

So here the status code is `200`. Count how often **each status code** occurs in the log, and save
the result to `~/status.txt`:

- one line for each status code: first how often it occurs, then the code
- the most frequent one first
- any number of spaces before and between the two numbers

The result has this shape, with other numbers:

```
     60 201
      7 410
```

Leave `~/access.log` unchanged.

## Hint 1

Separate the lines at the spaces and count through to the status code, starting with 1. If you keep
only that column, what remains is to count equal lines and to rank them.

## Hint 2

The code is the ninth word on the line. `awk '{ print $9 }'` or `cut -d ' ' -f 9` picks it. Then
`sort`, `uniq -c`, and a last `sort` by the count, as numbers, largest first.

## Explanation

```sh
awk '{ print $9 }' ~/access.log | sort | uniq -c | sort -nr > ~/status.txt
```

This is a pattern you'll use again and again. Only the first part changes with the question:

1. `awk` reduces each line to what you want to count.
2. `sort` brings equal values together, because `uniq` only compares neighbours.
3. `uniq -c` puts one line for each group, with its count in front.
4. `sort -nr` ranks the counts as numbers, the largest first.

To the tools, the ninth word is the code: the time and its `+0100` are two words, and
`"GET /cart HTTP/1.1"` is three. `cut -d ' ' -f 9` picks the same field here.

It is important to look in the right place. Searching for ` 404 ` or `500` anywhere in the line also
finds sizes and pages: `/products/500` is a product, not an error.

`awk` can count on its own, with one counter for each code:

```sh
awk '{ count[$9]++ } END { for (code in count) print count[code], code }' ~/access.log | sort -nr
```

Here the `-n` matters even more. `uniq` lines its counts up on the right, so a plain `sort -r` often
gives the same order by accident. `awk` doesn't, and then `9 500` comes before `87 304`.
