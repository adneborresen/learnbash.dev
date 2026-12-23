---
id: the-broken-link
title: The broken link
module: storage
concept: "Where a link leads, and finding broken ones"
introduces: ["readlink"]
reuses: ["ln -s", "find", "find -type", "rm", "ls -l"]
check: state
---

## Story

Apart from the logo, `~/website/pictures` has no pictures in it, only 14 links. They are named after
the place on the page, such as `front-1.jpg`, and lead to the real pictures in `~/studio`.

Yesterday Noor tidied up the studio and moved some pictures to better folders. Since then there are
three empty frames on the website.

## Goal

Find the three broken links in `~/website/pictures` and the folder in it, and repair them. Each must
be a symbolic link to **the same picture as before**: that picture has kept its name, only its folder is
another one now.

- The 11 links that still work stay as they are, even if one looks odd.
- Leave `~/studio` alone. The pictures are where Noor wants them.

## Hint 1

There are three questions, one after the other. Which links lead nowhere? Where did they lead? And
where is that picture now? For the last one you know a command already.

## Hint 2

- `find FOLDER -xtype l` prints the links in a folder that are broken.
- `readlink LINK` prints the path that is stored in a link, also when nothing is there any more.
- `find ~/studio -name …` finds the new place of a picture.

`ln -s` doesn't replace an existing link. Delete the old one first, or use `ln -sf`: the `f` stands for
"force" and replaces it in one step.

## Hint 3

For one of the three:

```sh
find ~/website/pictures -xtype l
readlink ~/website/pictures/front-4.jpg
find ~/studio -name wool-blanket.jpg
ln -sf ~/studio/textiles/wool-blanket.jpg ~/website/pictures/front-4.jpg
```

Do the same for the other two. When the first command prints nothing any more, no link is broken.

## Explanation

A symbolic link stores a path as text. Nobody updates that text: when the file moves, is renamed or
deleted, the link stays and leads nowhere. It is **broken**, or "dangling".

The message can be confusing. `ls` shows `front-4.jpg`, and still:

```
cat: front-4.jpg: No such file or directory
```

What is missing isn't the link but the file at the other end. In that situation, look at the link
itself:

| Command | Tells you |
|---|---|
| `readlink front-4.jpg` | the path stored in the link, whether it exists or not |
| `readlink -f front-1.jpg` | the real file at the end, as a full path, even through several links |
| `ls -l` | the same as the first, after the arrow, for every link in a folder |
| `find . -xtype l` | the broken links, also in the folders below |

`-type l` finds all links. `-xtype` looks at what is at the other end of the link instead: a file
(`f`), a folder (`d`), or, if there is nothing, still only the link (`l`). So `-xtype l` finds exactly
the broken ones. Not every `find` has `-xtype`; `find -L . -type l` does the same everywhere.

`front-2.jpg` leads to a folder called `old`, and `sale-5.jpg` to a picture of last year. That looks
wrong, but both work, and somebody has chosen them. Repair what is broken, and ask about the rest.

A usual mistake is to copy the picture to the place of the link. The page looks right again, but when
the studio replaces that picture with a better one, the website goes on showing the old copy.

If a whole folder moves, all links into it break at once. So before you move or rename something, it's
worth looking for links that lead there: `find ~/website -lname '*autumn*'` finds links by the path
stored in them.
