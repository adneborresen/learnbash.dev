---
id: busiest-hour
title: The busiest hour
kind: drill
level: Medium
topics: [text, pipes, awk]
check: answer
answer_label: Hour of the day
expected_answer: "09"
other_ways:
  by-its-place: The hour is always at the same place in the field, so `awk` can cut it out by position.
  count-from-the-right: '`awk` alone does the counting too, in an array with one entry for each hour. Fewer steps, and faster for a very large file.'
---

## Task

`~/access.log` is one day of a web server. Each line is one request, with its time in square brackets:

```
203.0.113.7 - - [14/Dec/2026:23:48:12 +0100] "GET /cart HTTP/1.1" 200 5120
```

This request belongs to hour `23`, which goes from 23:00:00 to 23:59:59. In which hour did the server
get the **most requests**?

Enter the hour the way it is written in the log, for example `23`.

## Hint 1

Reduce every line to its hour, then count equal lines and rank them. Check the first step on its own
before you count: is it an hour on every line? Not all visitors have an address like the one above.

## Hint 2

The hour comes after the first colon behind the `[`. So cut twice: first keep what comes after the
`[`, then the second field between the colons. Then `sort`, `uniq -c` and `sort -nr`.

## Explanation

```sh
cut -d '[' -f 2 ~/access.log | cut -d ':' -f 2 | sort | uniq -c | sort -nr | head -n 1
```

The first `cut` keeps everything after the `[`, so each line now begins with the date:
`14/Dec/2026:23:48:12 …`. The second one takes the field between the first two colons, which is the
hour. The rest is the usual ranking.

Why not `cut -d ':' -f 2` straight away? It works for most lines, and it says hour 14. But some
visitors have an IPv6 address, and those contain colons:

```
2001:db8:17::2 - - [14/Dec/2026:07:38:08 +0100] …
```

The second field of this line is `db8`. In the ranking, `db8` is even in third place, so a look at the
first few lines, instead of only the first, shows that something is wrong. Of the 96 requests between
nine and ten, 30 came from such addresses.

Searching for the hour has a similar problem: `grep -c ':14:'` also counts requests at 08:14:20.

`awk` can pick the characters by their place. The time is the fourth word on the line, and the hour
starts at its 14th character and is 2 characters long:

```sh
awk '{ print substr($4, 14, 2) }' ~/access.log | sort | uniq -c | sort -nr | head -n 1
```
