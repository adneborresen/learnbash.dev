---
id: traffic-report
title: "Review: traffic report"
module: regex-sed-awk
concept: "Review: from a raw log to a report"
introduces: []
reuses: [awk, awk arrays, END, printf, "sed s", quantifiers, "[0-9]", "grep -v", "sort -k", "{ }", "|", ">", quoting]
check: state
other_ways:
  all-in-awk: '`awk` can do the work of `grep` and `sed` here too: `!/…/` leaves out the bots, and `sub()` replaces text in a field, like `s` in `sed`.'
---

## Story

On Sunday evening, a TV programme about small shops showed ours for four minutes. Was it worth the
trouble? Amina would like to see which pages people looked at, and how much the web server had to send
out for them. All of it is in `~/access.log`, the server's log of that evening. One line is one request:

```
203.0.113.7 - - [13/Dec/2026:20:48:12 +0100] "GET /cart HTTP/1.1" 200 6140 "https://tv.example/" "Mozilla/5.0 Firefox/146.0"
```

The page follows the word `GET`. After the request in quotes come its status and the size of the answer in
bytes, then the page the visitor came from, and last the visitor's program.

## Goal

Write a report to `~/traffic.txt` that looks like this, with other pages and numbers:

```
Page                     Visits     Bytes
/                            31    158720
/cart                         9     55260
```

- **Which requests count:** only those with the status `200`. The others are errors, or pages that the
  browser already had. Requests from bots don't count either. A bot is a program whose name ends in `bot`
  or `Bot`, with a slash and a version number behind it, as in `SearchBot/2.1`.
- **What a page is:** some addresses have an addition that begins with a `?`. It doesn't belong to the
  page. `/cart?from=tv` is a visit to `/cart`.
- **The columns:** the page, 24 characters wide and on the left, then the number of visits, 6 characters wide,
  then the total of the bytes, 9 characters wide. The numbers stand on the right, and there is one space
  between two columns.
- **The order:** the titles are on the first line. Below them is one line for each page, the page with the
  most visits first.

Leave `~/access.log` as it is.

## Hint 1

Don't try to do it all at once. First leave out the requests that don't count, then shorten the addresses,
then count and add up for each page, and think of the order and the titles last. Look at the result after
every step.

## Hint 2

It matters where in the line something stands. `bot` is also a part of two products' names, and of
what some people had searched for. `200` is a status, but also the size of an error page and a part of a
product's name. And if you sort the report when the titles are already in it, they move as well.

## Hint 3

Check your report against this. There are 10 pages, with 312 visits and 4,874,688 bytes in all. The front
page `/` comes first with 74 visits, and `/about` last with 6. The tin robot and the water bottle are in
the list. `/robots.txt` isn't, because nobody but bots has looked at it.

## Explanation

This is one way to do it. Every tool does the part it's best at:

```sh
{
  printf '%-24s %6s %9s\n' Page Visits Bytes
  grep -vE '[Bb]ot/[0-9]' ~/access.log |
    sed -E 's/\?[^ ]*//' |
    awk '$9 == 200 { visits[$7]++; bytes[$7] += $10 }
      END { for (page in visits) printf "%-24s %6d %9d\n", page, visits[page], bytes[page] }' |
    sort -k 2 -nr
} > ~/traffic.txt
```

| Step | What it takes care of |
|---|---|
| `grep -v` | the bots are gone. The slash and the digit in the pattern save `tin-robot` and `water-bottle`, and everybody who had searched for a tin robot |
| `sed` | `/cart?from=tv` and `/cart` become the same text, so `awk` counts them as one page |
| `awk` | looks at the status where it stands, in field 9, and keeps two totals for each page |
| `sort` | orders the lines by the second column. The titles haven't been through here, so they stay on top |

The order of the steps isn't a matter of taste. If the addresses are shortened after the counting, the
front page is in the report twice, once with and once without `?from=tv`.

`[^ ]*` in the `sed` pattern means "up to the next space". With `.*`, everything to the end of the line would
have gone, along with the status and the bytes.

A log is made of text that looks alike everywhere. 32 requests on that evening have the size 200 and are
errors all the same. `grep 200` can't tell the difference, and a field in `awk` can. That is the best reason to
think in fields as soon as a line has any.

And was it worth it? The tin robot came second, right behind the front page. As for the bots, remember that
you can only leave out the honest ones. Some call themselves Firefox.
