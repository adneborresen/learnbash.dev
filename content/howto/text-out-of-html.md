---
title: How do I get the text out of an HTML page?
description: Turn a web page into plain text with w3m, take out a title, prices or links with xmllint, and what sed can and can't do.
category: Text and variables
keywords: [strip html tags, remove html tags, html to text, parse html in bash, extract title from html, get links from page, web scraping, xpath, xmllint, "&amp;"]
related: [howto/text-between-two-marks, commands/curl, commands/sed, commands/jq, guides/bash-or-python]
exercises: [correct-the-label, just-the-match]
setup: |
  cat > page.html <<'XSETUPX'
  <!DOCTYPE html>
  <html>
  <head>
  <title>Lamps &amp; more</title>
  <style>h1 { color: navy }</style>
  </head>
  <body>
  <h1>Our <em>lamps</em></h1>
  <ul>
  <li><a href="/desk">Desk lamp</a> <span class="price">24.90</span></li>
  <li><a href="/floor">Floor lamp</a> <span
    class="price">89.00</span></li>
  </ul>
  </body>
  </html>
  XSETUPX
---

```sh
w3m -dump page.html
```

```
Our lamps

  * Desk lamp 24.90
  * Floor lamp 89.00
```

`w3m` is a small browser for the terminal. With `-dump` it prints the page the way you'd read it. It also takes an
address: `w3m -dump https://example.com`. On Debian and Ubuntu, `sudo apt install w3m` adds it. It isn't on this machine.

## One thing from the page

`xmllint` understands how the page is built, and finds an element by its name, its place or its class. It's in the
package `libxml2-utils`, on a Mac it's there already, and on this machine it's missing too:

```sh
xmllint --html --xpath 'string(//title)' page.html 2> /dev/null
xmllint --html --xpath '//span[@class="price"]/text()' page.html 2> /dev/null
```

```
Lamps & more
24.90
89.00
```

| Expression | Finds |
|---|---|
| `string(//title)` | the text of the first `<title>`, with `&` for `&amp;` |
| `//h1` | every `<h1>`, with its tags |
| `//li/a/text()` | the text of each link directly in a list item, with `&amp;` as it is in the page |
| `//span[@class="price"]` | every `<span class="price">` |
| `//a/@href` | the address of every link, in the form `href="/desk"` |
| `string(//a/@href)` | the address of the first link, `/desk` |

`2> /dev/null` hides messages about HTML that `xmllint` finds unusual, such as `Tag nav invalid`. Leave it out if you get
no result: a wrong file name would be hidden too. For a page from the web, write
`curl -s https://example.com | xmllint --html --xpath '//h1' -`.

## Without an extra program

`sed` can remove everything between `<` and `>`. `grep .` leaves out the empty lines:

```run
sed 's/<[^>]*>//g' page.html | grep .
```

```output
Lamps &amp; more
h1 { color: navy }
Our lamps
Desk lamp 24.90
Floor lamp <span
  class="price">89.00
```

That's enough for a few lines you know. Here you also see where it ends:

- A tag that goes over two lines stays, because `sed` looks at one line at a time.
- The content of `<style>` and `<script>` isn't text, but `sed` can't know that.
- `&amp;` should be `&`. HTML has over two thousand such names.

For one element on one line, take only what stands between its tags:

```run
sed -n 's|.*<title>\(.*\)</title>.*|\1|p' page.html
```

```output
Lamps &amp; more
```

And the addresses of all links:

```run
grep -o 'href="[^"]*"' page.html | cut -d '"' -f 2
```

```output
/desk
/floor
```

In a real page, that also finds the style sheets and icons in `<head>`, which have an `href` too.

## Python is often there already

It can translate `&amp;` and its relatives. Put this behind any of the `sed` lines above:

```sh
sed -n 's|.*<title>\(.*\)</title>.*|\1|p' page.html |
  python3 -c 'import html, sys; print(html.unescape(sys.stdin.read()), end="")'
```

This prints `Lamps & more`. Python can also read the page the way `xmllint` does, with its module `html.parser`. When you
need more than one or two values, write the whole thing in [Python](/guides/bash-or-python/).

## Usual mistakes

- **`s/<.*>//g`** removes everything from the first `<` of a line to the last `>`, with the text in between.
- **`ZÃ¼rich` instead of `Zürich`.** The page doesn't say that it's written in UTF-8, so `xmllint` guesses wrong. Say it
  in front: `{ echo '<meta charset="utf-8">'; cat page.html; } | xmllint --html --xpath '//h1' - 2> /dev/null`.
- **The page is nearly empty.** `curl` gets the HTML before any JavaScript runs. Many pages load their content
  afterwards, often as JSON: the network tab of the browser's developer tools shows from where. Read that with
  [`jq`](/commands/jq/).
- **It worked last month.** Whoever runs the site can change the page at any time. Let the script stop with a message
  when a value is empty.
