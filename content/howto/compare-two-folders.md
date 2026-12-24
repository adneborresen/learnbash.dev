---
title: How do I compare two folders?
description: See which files are missing or different in a copy of a folder with diff -rq, also across two machines with rsync.
category: Files and folders
keywords: [diff directories, compare directories, find missing files, folder differences, check backup complete, what is different, sync check]
related: [commands/diff, commands/rsync, commands/comm, howto/find-duplicate-files, guides/backups]
exercises: [only-in-the-first, an-exact-copy]
setup: |
  mkdir -p site/pages
  printf '<h1>Shop</h1>\n' > site/index.html
  printf '<p>Open from 9 to 5</p>\n' > 'site/pages/opening hours.html'
  printf 'body { color: navy }\n' > site/main.css
  cp -a site backup
  printf '<p>Open from 9 to 6</p>\n' > 'site/pages/opening hours.html'
  printf '<h1>Contact</h1>\n' > site/contact.html
  printf 'old\n' > backup/pages/sale.html
  touch -d '2026-03-01 10:00' site/* site/pages/* backup/* backup/pages/*
---

```run
diff -rq backup site
```

```output
Only in site: contact.html
Files 'backup/pages/opening hours.html' and 'site/pages/opening hours.html' differ
Only in backup/pages: sale.html
```

`-r` goes through all folders, and `-q` names the files that differ without showing how. `diff` compares the
contents, not the dates. If the folders are the same, it prints nothing.

## What changed in a file?

Without `-q` you see the changes of every file. For one of them:

```run
diff backup/pages/'opening hours.html' site/pages/'opening hours.html'
```

```output
1c1
< <p>Open from 9 to 5</p>
---
> <p>Open from 9 to 6</p>
```

`<` is the first file, `>` the second.

## Only the names

For very large files, comparing the contents takes long. To see only which files are missing, compare the two lists:

```run
diff <(cd backup && find . | sort) <(cd site && find . | sort)
```

```output
1a2
> ./contact.html
6d6
< ./pages/sale.html
```

`<( )` hands the output of a command to `diff` like a file. The `cd` happens only inside it.

## A folder on another machine

`rsync` compares over SSH. `-n` makes sure that nothing is copied, `-c` compares the contents, and `-i` shows what
would happen:

```run
rsync -rcni --delete site/ backup/
```

```output
>f+++++++++ contact.html
*deleting   pages/sale.html
>fc.T...... pages/opening hours.html
```

`+++++++++` marks files that only the first folder has, `deleting` files that only the second one has, and `c`
different contents. For another machine, write `ada@web01:/srv/www/site/` as the second folder; `rsync` must be
installed there too. Both names end in a slash.

## In a script

The exit status is 0 when the folders are the same, 1 when they differ, and 2 when something went wrong, such as a
missing folder:

```run
if diff -rq backup site > /dev/null; then
  echo "The backup is complete."
else
  echo "The backup differs."
fi
```

```output
The backup differs.
```

## Usual mistakes

- **A long list from a folder that doesn't matter.** Leave it out with `-x`: `diff -rq -x node_modules -x .git a b`.
- **Permissions and dates aren't compared.** `rsync -ani --delete site/ backup/` shows those differences too.
- **`-n` forgotten.** Then `rsync --delete` changes the second folder. Type the `n` first.
