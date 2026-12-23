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

To see the lines as they would be afterwards, leave out `-i`. Then `sed` only prints, and with `-n` and a `p` at the
end only the changed lines:

```run
grep -rlZ 'old-shop\.example' site |
  xargs -0 -r sed -n 's/old-shop\.example/shop.example/gp' | sort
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

When all is well, delete the originals. You've just seen the list, so add `-delete`:
`find site -name '*.bak' -delete`.

In a folder under Git you don't need copies. `git diff` shows every change.

## Only certain files

`grep` chooses the files. Leave out `.git`: a changed file in there can damage the repository.

```sh
grep -rlZ --include='*.html' --exclude-dir=.git 'old' . |
  xargs -0 -r sed -i 's/old/new/g'
```

## Usual mistakes

- **A dot matches any character.** Write `\.`, as above. `*`, `[`, `^`, `$` and `\` need a backslash too, and in the new
  text `&` and `\`.
- **The text contains slashes.** Take another separator for `sed`: `s|/srv/photos|/mnt/photos|g`.
- **Longer words change too**: `s/shop/store/g` turns `workshop` into `workstore`. `s/\bshop\b/store/g` takes only
  whole words, and `grep -w` finds them.
- **Running it twice.** When the new text contains the old one, as in `s/shop/my shop/g`, the second run gives
  `my my shop`. It also changes the `.bak` copies and makes `.bak.bak` files. `grep … --exclude='*.bak'` leaves them out.
- **On a Mac**, it's `grep -rl --null` instead of `-rlZ`, and `sed -i ''` with an empty text after `-i`.
