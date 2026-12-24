---
id: site-says-forbidden
title: The site says 403
kind: fix
level: Medium
topics: [network, permissions]
check: state
---

## Task

The shop's website runs on this machine, at `http://localhost:8080/`. Its pages are in `~/site`.
The shop's owner writes:

> The front page is fine, but `http://localhost:8080/sale/winter/` only says **403 Forbidden**. The page
> is there, I can open the file myself! I set the permissions of the page again, twice. No change.

Repair it. In the end:

- visitors can read the winter sale, its price list `prices.txt` and the summer sale,
- `~/site/drafts` stays closed to visitors, because those pages aren't public yet,
- nobody else on this machine may change the site.

## Hint 1

403 is the web server's answer when it isn't allowed to read something. It isn't logged in as you: `ps`
shows which user it runs as, and its error log, below `/var/log`, says which file it tried to open
and why that failed.

## Hint 2

To open a file, a program needs permission for the file **and** for every folder on the way to it.
`namei -l ~/site/sale/winter/index.html` lists them all, one per line. Look for the one where the last
three permission letters are missing.

## Explanation

Start where the visitor is, then follow the request to the file:

```sh
curl -i http://localhost:8080/sale/winter/     # HTTP/1.1 403 Forbidden
tail -n 2 /var/log/web/error.log               # open() "…/winter/index.html" failed (13: Permission denied)
ps -eo user,args | grep '[t]cpsvd'             # the server runs as www-data
namei -l ~/site/sale/winter/index.html
```

`namei -l` shows the permissions of every part of a path. These are the last four:

```
drwxr-xr-x learner learner site
drwx------ learner learner sale
drwxr-xr-x learner learner winter
-rw-r--r-- learner learner index.html
```

The page and its own folder are fine. But `sale`, one level up, is only open to you, and `www-data`
isn't you. That's also why the owner could open the file and the server couldn't.

```sh
chmod o+rx ~/site/sale
```

For a folder, **`x`** is the permission to go through it to something inside, and **`r`** the
permission to list the names in it. The server only needs `x` here, so `chmod o+x` or `chmod 711` is
enough as well. `r` alone is not: it shows names, but nothing can be opened.

Usual mistakes:

- **Changing only the file.** It was readable all along.
- **`chmod -R o+rX ~/site`** opens everything below, the drafts included. Repair the one folder.
- **`chmod 777`** makes the page appear, and lets every user and every program on the machine rewrite
  it. A web server that only shows files never needs write permission.
