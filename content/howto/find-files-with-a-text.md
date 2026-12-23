---
title: How do I find all files that contain a text?
description: List every file in a folder and the folders inside it that contains a word or a sentence, with one grep command.
category: Files and folders
keywords: [search text in files, grep recursive, find string in files, search file contents, which file contains, search all files in folder, files containing word]
related: [commands/grep, howto/replace-text-in-many-files, commands/find, howto/count-how-often]
exercises: [search-every-folder, find-the-setting]
setup: |
  mkdir -p site/pages site/node_modules/menu
  printf '<h1>Shop</h1>\n<p>Call 555.0100</p>\n' > site/index.html
  printf '<p>Call 555.0100 before noon.</p>\n' > 'site/pages/about us.html'
  printf '<p>We ship 5550100 parcels.</p>\n' > site/pages/numbers.html
  printf 'phone = 555.0100\n' > site/shop.conf
  printf '// 555.0100\n' > site/node_modules/menu/index.js
---

```sh
grep -rl 'the text' folder
```

`-r` goes through the folder and all folders inside it, `-l` prints only the names of the files. For the folder
you're in, write a dot: `grep -rl 'the text' .`

```run
grep -rl '555.0100' site | sort
```

```output
site/index.html
site/node_modules/menu/index.js
site/pages/about us.html
site/pages/numbers.html
site/shop.conf
```

`grep` lists the files in the order it finds them; `sort` puts the names in order.

## A file is listed that doesn't contain it

`numbers.html` contains `5550100`, without a dot. In a pattern, a dot stands for any character. `-F` takes the
text exactly as it is:

```run
grep -rlF '555.0100' site | sort
```

```output
site/index.html
site/node_modules/menu/index.js
site/pages/about us.html
site/shop.conf
```

## Only certain files, or not that folder

`--include` chooses files by name, `--exclude-dir` leaves out a whole folder. Both can be given several times:

```run
grep -rlF --include='*.html' '555.0100' site | sort
grep -rlF --exclude-dir=node_modules '555.0100' site | sort
```

```output
site/index.html
site/pages/about us.html
site/index.html
site/pages/about us.html
site/shop.conf
```

## Show the lines as well

Without `-l` you see the lines, and with `-n` their numbers:

```run
grep -rnF --include='*.html' '555.0100' site | sort
```

```output
site/index.html:2:<p>Call 555.0100</p>
site/pages/about us.html:1:<p>Call 555.0100 before noon.</p>
```

## Files that contain two texts, or not this one

`-Z` and `xargs -0` hand the names over whole, also those with spaces. The second `grep` searches only the files
that the first one found. A capital `-L` lists the files **without** a match:

```run
grep -rlZF '555.0100' site | xargs -0 -r grep -l 'noon'
grep -rLF --include='*.html' '555.0100' site
```

```output
site/pages/about us.html
site/pages/numbers.html
```

## Usual mistakes

- **`grep TEXT *`** looks only at the files in this folder and says `Is a directory` for each folder.
- **Capitals.** `Call` isn't `call`. `-i` ignores the difference.
- **`Permission denied`** for some files. `2> /dev/null` hides these messages, `sudo` lets `grep` read the files.
- **PDF and Word files** hold their text compressed, so `grep` doesn't find it there.
- **You know the name, not the contents.** Then it's `find folder -name '*invoice*'`, see
  [find](/commands/find/).
