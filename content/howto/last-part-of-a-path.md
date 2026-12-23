---
title: How do I get the last part of a path?
description: Get the file name from a path in Bash, the name of the current folder, or the folder that a file is in.
category: Text and variables
keywords: [filename from path, name of current directory, parent folder name, basename, remove directory from path, last component, everything after last slash, file name from url]
related: [commands/basename, commands/dirname, syntax/string-operations, howto/name-without-extension, commands/realpath]
exercises: [parts-of-a-path]
setup: |
  printf '/srv/shop/index.html\n/srv/shop/photos/lamp.png\n' > changed.txt
  mkdir -p projects/webshop
---

```sh
name=${path##*/}
```

`##*/` removes everything up to the last slash. Without a slash, the text stays as it is.

```run
path=/srv/shop/photos/lamp.png
echo "${path##*/}"
echo "${path%/*}"
```

```output
lamp.png
/srv/shop/photos
```

The second line is the other half: `%/*` removes the last slash and what follows, and leaves the folder.

## The path may end with a slash

`/srv/shop/` has nothing after its last slash, so `##*/` gives an empty text. `basename` knows this case:

```run
folder=/srv/shop/
echo "[${folder##*/}]"
basename "$folder"
```

```output
[]
shop
```

Paths of folders often end like this, because Tab adds the slash. For what comes from a person, use
[`basename`](/commands/basename/).

## The name of the current folder

`PWD` always holds the full path of the current folder:

```run
cd projects/webshop
echo "${PWD##*/}"
cd ~
```

```output
webshop
```

## The name of the folder a file is in

Two steps: cut off the file, then take the last part of what's left:

```run
folder=${path%/*}
echo "${folder##*/}"
```

```output
photos
```

## The file in a web address

```run
url="https://shop.example/files/prices.csv?month=5"
file=${url##*/}
echo "${file%%\?*}"
```

```output
prices.csv
```

The second step removes the question mark and everything after it. The backslash is needed, because `?` alone
means "any character".

## A whole list of paths

`sed` changes every line of a file. `|` separates the parts here, so that the slash needs no backslash:

```run
sed 's|.*/||' changed.txt
```

```output
index.html
lamp.png
```

## Usual mistakes

- **`${path##/*}`** removes everything, because the slash and the star are the wrong way round.
- **`${path#*/}`** with one `#` stops at the *first* slash: `srv/shop/photos/lamp.png`.
- **`${path%/*}` when there's no slash** is the file name, not a folder. `dirname lamp.png` gives `.`, which is
  right.
