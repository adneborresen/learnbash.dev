---
id: ask-the-server
title: Ask the server
module: servers
concept: "Requesting a web address and saving the answer"
introduces: [curl]
reuses: [">", grep, less]
check: state
---

## Story

The shop sells olive oil from a cooperative in Crete. Its price list is on a small web server, `http://oil.test/`.
Samira always opened the page in her browser and saved the file with the mouse. This server has no screen, no
browser and no mouse. But the price list has to get here, today and every Monday from now on.

Last Monday, somebody tried the address from an old mail. The file that arrived looked fine in the list of files. It
was even larger than usual. Half an hour later, all oils on the website had the price `404`.

## Goal

Save the cooperative's **current** price list as `~/oil-prices.csv`, exactly as their server sends it.

You know only the address of the front page, `http://oil.test/`. Look at that first: it says where the list is. The
address of a file that is linked as `lists/example.csv` there is `http://oil.test/lists/example.csv`.

Before you are done, look into the file you have saved. Is it a price list?

## Hint 1

A browser sends a request to a server and draws the answer. There is a command that only does the first half: it
prints the answer as text. For a page, that is the HTML the browser would have read. The links are in there too,
after `href=`.

## Hint 2

The command is `curl`, with an address behind it: `curl http://oil.test/`. To save the answer instead of printing it,
give it a name with `-o NAME`. While it saves, `curl` shows a table with its progress. The options `-sS`
turn that off, but not the error messages.

## Hint 3

The front page has a link to the list of this year. So:

```sh
curl -sS -o ~/oil-prices.csv http://oil.test/lists/2027/prices.csv
```

Then read the file with `cat ~/oil-prices.csv`.

## Explanation

**`curl URL`** asks a web server for an address and prints what comes back. Nothing is drawn and nothing is
clicked, so it works in a script, on a machine without a screen, and at six in the morning.

| Option | Effect |
|---|---|
| `-o NAME` | saves the answer under this name |
| `-O` | saves it under the name at the end of the address |
| `-s` | "silent": no progress table, but no error messages either |
| `-S` | shows errors in spite of `-s` |
| `-L` | follows the server if it says that the page has moved |

`-s` and `-S` belong together: `-sS` is quiet as long as all is well. You could also use the shell's `>` instead of
`-o`. The progress table appears whenever the output goes into a file or a pipe, because then it can't get in the way of
the answer.

**What `curl` doesn't tell you.** If the address is wrong, the server still answers, with a page that explains the
problem. For `curl` this is an answer like any other. It saves it and reports success:

```
$ curl -sS -o oil-prices.csv http://oil.test/prices.csv
$ cat oil-prices.csv
<HTML><HEAD><TITLE>404 Not Found</TITLE></HEAD>
...
```

That is what happened last Monday. With the option `-f`, `curl` treats such an answer as a failure and saves nothing. The
next challenge is about that. Until then: look into what you have downloaded.

There are real errors as well. They tell you how far the request got:

| Message | Meaning |
|---|---|
| `Could not resolve host` | nobody knows this name; is it misspelt? |
| `Could not connect to server` | the machine is known, but nobody is listening on that port |

Put addresses in quotes if they contain `?` or `&`, as in `curl "http://oil.test/search?q=oil&page=2"`. For the
shell these signs mean something else.

If a machine doesn't have `curl`, it often has `wget`. `wget URL` saves the file right away, under its own name.
