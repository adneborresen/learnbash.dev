---
id: slowest-requests
title: The slowest requests
kind: drill
level: Medium
topics: [text, pipes]
check: state
---

## Task

The shop's web server notes how long each request took. Every line of `~/requests.log` has five
columns: the time of day, the method, the status, the **seconds** it took, and the page.

```
07:12:31 GET 200 0.187 /products/kettle
```

When a visitor gave up before the answer came, there is a `-` instead of the seconds.

Save the **five slowest** requests to `~/slowest.txt`: the complete lines, as they are in the log, the
slowest one first. Leave `~/requests.log` unchanged.

## Hint 1

If the whole log were in order of the seconds, with the largest number at the top, you would only need
its beginning.

## Hint 2

`sort -k NUMBER` orders lines by a column. Add what it takes to compare numbers by their value, and to
get the largest first. Then keep five lines.

## Explanation

```sh
sort -k 4 -nr ~/requests.log | head -n 5 > ~/slowest.txt
```

`-k 4` compares the lines by their fourth column, `-n` by the value of the number, and `-r` puts the
largest first. Columns are separated by spaces unless you say otherwise. `sort` moves complete lines,
so the time and the page stay with their number.

Without `-n`, the result starts with `9.871`. As text, a 9 is more than the 3 at the start of
`31.207`, so 31 seconds would end up far below. That is the most common mistake here, and the output
looks sorted.

`-n` understands decimals, so `9.6` is correctly slower than `9.58`. A `-` isn't a number and counts
as 0, which puts the cancelled requests at the other end.

If you only want to see some of the columns, cut them out **after** sorting:

```sh
sort -k 4 -nr ~/requests.log | head -n 5 | cut -d ' ' -f 4,5
```

With `awk` you can ask a slightly different question: which requests took longer than 9 seconds,
however many there are?

```sh
awk '$4 > 9' ~/requests.log
```
