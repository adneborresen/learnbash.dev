---
title: How do I replace a text in many files?
description: Replace a word or an address in all files of a folder with grep and sed, after looking at exactly what would change.
category: Files and folders
keywords: [find and replace in files, search and replace, replace string recursively, sed multiple files, grep and sed, change text everywhere]
related: [commands/sed, howto/find-files-with-a-text, howto/variable-in-sed-or-awk, commands/xargs, commands/diff]
exercises: [change-it-everywhere, edit-the-file-itself]
setup: |
  mkdir -p site/pages
  printf '<h1>Shop</h1>\n<a href="http://old-shop.example/cart">Cart</a>\n' > site/index.html
  printf 'Write to help@old-shop.example.\n' > 'site/pages/about us.html'
  printf '<p>No address here.</p>\n' > site/pages/news.html
  touch -d '2026-03-01 10:00' site/index.html site/pages/*.html
---

```sh
grep -rn 'old-shop\.example' site
grep -rlZ 'old-shop\.example' site |
  xargs -0 -r sed -i 's/old-shop\.example/shop.example/g'
```

The first line only shows what will be changed. In the second, `grep -l` finds the files that contain the text,
and `sed -i` replaces it in each. `-Z` and `-0` keep names with spaces whole, and with `-r` nothing happens if no
file was found.

## Look first

```run
grep -rn 'old-shop\.example' site | sort
```

```output
site/index.html:2:<a href="http://old-shop.example/cart">Cart</a>
site/pages/about us.html:1:Write to help@old-shop.example.
```

To see the lines as they would be afterwards, let `sed` print them. Without `-i` it changes nothing. `-n` and the
`p` at the end print only the changed lines:

```run
grep -rlZ 'old-shop\.example' site |
  xargs -0 -r sed -n 's/old-shop\.example/shop.example/gp'
```

```output
<a href="http://shop.example/cart">Cart</a>
Write to help@shop.example.
```

## Then replace

`-i.bak` instead of `-i` keeps each original, with `.bak` at the end of its name:

```run
grep -rlZ 'old-shop\.example' site |
  xargs -0 -r sed -i.bak 's/old-shop\.example/shop.example/g'
diff site/index.html.bak site/index.html
find site -name '*.bak' | sort
```

```output
2c2
< <a href="http://old-shop.example/cart">Cart</a>
---
> <a href="http://shop.example/cart">Cart</a>
site/index.html.bak
site/pages/about us.html.bak
```

When all is well, delete the originals. That was the list, so add `-delete`:

```run
find site -name '*.bak' -delete
```

In a folder under Git you don't need copies: `git diff` shows every change, and `git restore .` takes back
everything that isn't committed yet.

## Only certain files

`grep` chooses the files. Leave out `.git`: a changed file in there can damage the repository.

```sh
grep -rlZ --include='*.html' --exclude-dir=.git 'old' . | xargs -0 -r sed -i 's/old/new/g'
```

## The text contains slashes

Take another separator for `sed`, such as `|`. Then the slashes need nothing in front of them:

```sh
grep -rlZ '/srv/photos' site | xargs -0 -r sed -i 's|/srv/photos|/mnt/photos|g'
```

## Usual mistakes

- **A dot matches any character.** Write `\.`, as above. `*`, `[`, `^`, `$` and `\` need a backslash too.
- **Longer words change too**: `s/shop/store/g` turns `workshop` into `workstore`. `s/\bshop\b/store/g` takes only
  whole words, and `grep -w` finds them.
- **Replacing it twice.** When the new text contains the old one, as in `s/shop/my shop/g`, a second run gives
  `my my shop`.
- **`sed -i` on every file** (`find … -exec sed -i …`) works, but gives also the files without the text a new date.
- **On a Mac**, it's `sed -i '' 's/…/…/g'`, with an empty text after `-i`.
