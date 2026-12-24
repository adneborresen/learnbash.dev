---
id: go-live
title: "Review: go live"
module: servers
concept: "Review: copying a new version to a server and making sure that it arrived"
introduces: []
reuses: [ssh, scp, rsync, curl, "curl -w", jq, chmod octal, while read, ">>"]
check: state
other_ways:
  copy-and-tidy-up: "scp for the files, and the rest by hand on the server. xargs asks for all pages, and curl writes the lines itself."
---

## Story

Tonight, version 4.2 of the shop's website goes live. Henrike and Duc have worked on it for a month, and
it is ready in `~/new-site`.

The last time, somebody copied the files, said "done" and went home. For two days, nobody could open the
page with the shop's phone number, and so nobody could call to say so. This time you do it, and you go
home when you have seen every page yourself.

## Goal

The website is `http://shop.test/`. It shows the files in the folder `www` of the user `shop` on the
server `web01`, where your key lets you in. The web server was started in that folder, so keep the
folder itself and only change what is in it.

When you are done:

- **The new version is there.** `www` on `web01` contains the same files as `~/new-site`. Files that
  only the old version had are gone, so `http://shop.test/christmas-sale.html` answers with 404.
- **Every address in `~/pages.txt` answers with 200.** If one doesn't, find out why and put it right.
- **There is a report**, `~/go-live.txt`. Its first line says which version the website itself gives in
  `http://shop.test/version.json`. Then comes one line for each address in `~/pages.txt`, in the same
  order, with the status code in front:

```
version 4.2
200 http://shop.test/
200 http://shop.test/lamps.html
```

and so on. The contents of the pages in `~/new-site` stay as they are.

## Hint 1

There are three jobs, and all of them can be done from here: bring the new version over, ask the website
for each page, and write down what it said. Look first at what is on the server now and at what the
website says about its version. Then you will notice whether something has changed.

## Hint 2

After the first job, the folder on the server should be the same as the one here: the files directly in
it, not one level deeper, and nothing left from before. A look at the front page only tells you about
the front page. So ask for all the addresses on the list.

## Hint 3

One page doesn't answer with 200 although it has arrived. The web server is a program with a user of its
own, and it can only show what it may read. Compare the permissions of that file with those of its
neighbours. The report comes last: seven lines, a version and six times 200.

## Explanation

Putting a new version online always has the same three steps, whether by hand or with a large tool:

1. **Copy.** Make the server the same as the new version. Deleting what is old is part of it: a
   forgotten page stays online for years, with prices nobody honours.
2. **Check from outside.** Files on a disk aren't a website yet. Ask the way a visitor does, for every
   page that matters.
3. **Write it down.** Tomorrow somebody will want to know which version is running, and since when.

A way to do it:

```sh
rsync -avn --delete ~/new-site/ shop@web01:www/     # what would happen?
rsync -av --delete ~/new-site/ shop@web01:www/

while IFS= read -r page; do
  echo "$(curl -s -o /dev/null -w '%{http_code}' "$page") $page"
done < ~/pages.txt
```

`blankets.html` didn't answer with 200. On Duc's computer the file had the permissions `-rw-------`, and
`rsync -a` carries those over faithfully. The user `shop` could read it, but the web server runs as
another user. (This one answers with 404 in such a case, others with 403, "Forbidden".)
`ssh shop@web01 chmod 644 www/blankets.html` repairs it on the server. It is even better to do it in
`~/new-site` and copy again, because otherwise the next version brings the problem back.

What went wrong in other shops on evenings like this:

- **One folder too deep.** Without the slash after `new-site`, everything lands in `www/new-site`. There
  is no error, and visitors see the old version.
- **The wrong witness.** The copying says that it worked, and it did. It only says nothing about the
  website.
- **No way back.** Here, the old version was overwritten. Before a real launch, keep a copy of it:
  `ssh shop@web01 cp -a www www-4.1`.

The check is worth a script of its own, because then it is quick enough to run every time. In the last
part you will write one that watches a website, and one that puts a new version online and brings the old
one back with a single command.
