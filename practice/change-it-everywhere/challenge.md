---
id: change-it-everywhere
title: Change it everywhere
kind: drill
level: Medium
topics: [sed, search]
check: state
other_ways:
  prune-and-old-copies: "`-prune` keeps `find` out of the folder `backup` altogether. `-i.old` leaves a copy of every file next to it, under a name that isn't taken yet. The pattern does without `\\b`: before the name there must be the start of the line or something that isn't a letter."
---

## Task

The shop is getting a new domain name: `shop.example` becomes `harbour-goods.example`. The name is
all over the configuration in `~/site`.

Replace it in every file under `~/site` whose name ends in `.conf`, wherever it occurs:

```
https://www.shop.example/login   →   https://www.harbour-goods.example/login
```

- Names in front of it, as in `www.shop.example` or `info@shop.example`, stay.
- `workshop.example` belongs to a partner, and `shop_example` is a database. Both stay as they are.
- The backups stay byte for byte: everything in the folder `backup`, and files ending in `.bak`.
- Other files, such as `.txt`, stay too.

## Hint 1

Two questions, one after the other: which files, and what exactly to replace. Look at every line
that contains the name before you change anything. In a pattern, some of its characters mean more
than themselves.

## Hint 2

`find` can leave out a folder with `! -path '*/backup/*'` and hand the files to `sed -i` with
`-exec … {} +`. In the pattern for `sed`, `\.` is a real dot and `\b` the edge of a word. A line can
have the name more than once.

## Explanation

```sh
find ~/site -name '*.conf' ! -path '*/backup/*' -exec sed -i 's/\bshop\.example\b/harbour-goods.example/g' {} +
```

`find` chooses the files: the name has to end in `.conf`, so `shop.conf.bak` is out, and the path
must not go through a folder `backup`. `-exec … {} +` hands them to `sed`, also the one with a space
in its name.

The pattern needs care in two places:

- A dot in a pattern stands for *any* character. `shop.example` therefore also fits `shop_example`,
  and the shop would no longer find its database. `\.` is a real dot.
- `workshop.example` ends with `shop.example`. `\b` asks for the edge of a word, and between the `k`
  and the `s` there is none. In `www.shop.example` there is one, because a dot isn't a letter.

In the replacement, a dot is just a dot.

First look, then change. This shows every line that will be affected:

```sh
grep -rn --include='*.conf' --exclude-dir=backup '\bshop\.example\b' ~/site
```

`grep` with `-l` instead of `-n` prints only the file names, which leads to the other common way:

```sh
grep -rlZ --include='*.conf' --exclude-dir=backup '\bshop\.example\b' ~/site | xargs -0 sed -i 's/…/…/g'
```

`-Z` and `-0` keep names with spaces in one piece. This way `sed` only touches files that contain
the name, so the others keep their date.

`sed -i.bak` normally is a good precaution, but not here: it would write its copy over the
`shop.conf.bak` that is already there.
