---
id: did-it-answer
title: Did it really answer?
module: servers
concept: "The status code tells whether a website is all right"
introduces: ["curl -w"]
reuses: [curl, "/dev/null", "$( )", "$1", if, "[ ]", exit]
check: state
edit: [site-ok.sh]
other_ways:
  fail-option: "The option -f makes curl itself fail on a code of 400 or more, so the if can look at curl."
---

## Story

Eluned wrote `~/site-ok.sh` to keep an eye on the shop. Cron runs it every ten minutes, and it says `OK`
or `PROBLEM`. On Saturday night it said `OK` 53 times in a row. Meanwhile, every customer who wanted to
pay saw a white page with the words `Service Unavailable`.

The script asks with `curl` whether the server answers. It did answer, every time. It said that it was
broken.

## Goal

Every answer of a web server begins with a **status code** of three digits. 200 means that all is well.
From 400 on, it is an error. Change `~/site-ok.sh` so that it looks at the code:

| The address | It prints | Exit status |
|---|---|---|
| answers with 200 | `OK 200` | 0 |
| answers with an error, such as 503 | `PROBLEM 503` (with the real code) | 1 |
| doesn't answer at all | `PROBLEM 000` | 1 |

It prints this one line and nothing else. You can try it with these three addresses, and with a fourth
where nobody is listening:

```sh
./site-ok.sh http://shop.test/
./site-ok.sh http://shop.test/summer-sale
./site-ok.sh http://shop.test/cgi-bin/checkout
./site-ok.sh http://shop.test:81/
```

## Hint 1

`curl` saves or prints whatever comes back, and an error page is an answer as well. But `curl` has read
the code, and it can print it for you. You don't need the page itself this time, so it can go where
unwanted output goes.

## Hint 2

`-w '%{http_code}'` ("write out") makes `curl` print the status code after the answer. `-o /dev/null`
throws the answer away. Together with `-s`, only the code is left, and with `$( )` you can keep it in a
variable.

If nobody answers, the code is `000` without any help from you.

## Hint 3

Begin the script with:

```sh
code=$(curl -s -o /dev/null -w '%{http_code}' "$1")
```

Then compare: if `[ "$code" = 200 ]`, print `OK $code`. Otherwise print `PROBLEM $code` and end with
`exit 1`.

## Explanation

To `curl`, a request has worked when an answer came back. What the answer says is your business. That is
why its exit status is 0 even for a page full of apologies, and why Eluned's script was content.

The status code is what the server itself thinks of its answer:

| Code | Means | Who has to do something |
|---|---|---|
| 200 | here you are | nobody |
| 301, 302 | it is somewhere else now | `curl` can follow with `-L` |
| 401, 403 | log in first, or: not for you | the visitor, or whoever set the permissions |
| 404 | there is nothing at this address | whoever wrote the address or moved the page |
| 500, 502, 503 | something is wrong on this side | whoever looks after the server |

The first digit says most of it: 2 is good, 3 goes on elsewhere, with 4 the request was wrong, with 5
the server. `000` isn't a real code. `curl` prints it when there was no answer to take a code from.

There are two ways to use this in a script:

- **`-w '%{http_code}'`** gives you the number, so you can tell a 404 from a 503 or write it into a log.
- **`-f`** ("fail") makes `curl` itself fail with status 22 if the code is 400 or more, and it doesn't
  print the page. That is enough for a simple yes or no:
  `curl -sf -o /dev/null "$url" || echo "problem"`. Use it for downloads too, then no error page ends up
  in your file.

The `%{…}` is `curl`'s own way of writing, not Bash's. Single quotes keep Bash away from it. Other
useful names are `%{time_total}`, how many seconds it took, and `%{url_effective}`, where you ended up
after `-L`.

A script that watches a website also needs a limit for the time, because a server can accept the call
and then say nothing for minutes: `curl -m 10` gives up after ten seconds.

And even 200 isn't the whole truth. A shop with an empty product list can answer 200 as well. To be
sure, look for a word that must be on the page.
