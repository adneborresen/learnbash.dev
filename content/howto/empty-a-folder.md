---
title: How do I empty a folder without deleting it?
description: "Delete everything inside a folder, hidden files too, and keep the folder itself: with find, and safely when its name is in a variable."
category: Files and folders
keywords: [delete all files in a folder, clear directory, delete folder contents, rm -rf folder/*, remove hidden files, clean directory, empty directory, keep directory]
related: [commands/find, commands/rm, howto/delete-all-files-except-one, howto/is-the-folder-empty, syntax/default-values]
exercises: [clear-out-the-old, a-name-that-isnt-set]
setup: |
  mkdir -p cache/pages cache/.tmp uploads/2026
  touch cache/menu.html cache/.lock cache/pages/lamp.html cache/.tmp/part1
  touch uploads/logo.png uploads/2026/desk.jpg
---

```sh
find cache -mindepth 1
find cache -mindepth 1 -delete
```

The first line lists everything that would go. If that's right, run it again with `-delete`. There is no undo.

`-mindepth 1` leaves out the folder `cache` itself, so it stays, with its owner and permissions. Hidden files and all
folders inside are deleted with the rest:

```run
find cache -mindepth 1 | sort
find cache -mindepth 1 -delete
ls -A cache
ls -d cache
```

```output
cache/.lock
cache/.tmp
cache/.tmp/part1
cache/menu.html
cache/pages
cache/pages/lamp.html
cache
```

`ls -A` printed nothing: the folder is empty.

## Only the files, and keep the folders

```run
find uploads -type f -delete
find uploads
```

```output
uploads
uploads/2026
```

## Why not `rm -rf cache/*`?

It leaves hidden files, because `*` doesn't match names that begin with a dot. With very many files, it fails with
[`Argument list too long`](/errors/argument-list-too-long/). And it's dangerous when the name of the folder comes from a
variable. If the variable is empty, only `/*` is left. `echo` shows what the shell makes of it:

```run
dir=""
echo rm -rf "$dir"/*
```

```output
rm -rf /bin /dev /etc /home …
```

That would delete the whole system, as far as you're allowed to. `rm` refuses to delete `/`, but here it never sees a `/`
alone. The same happens with a spelling mistake in the variable's name. `find` stops with an error when the name is empty,
as long as you keep the quotes:

```run
find "$dir" -mindepth 1 -delete
```

```output
find: ‘’: No such file or directory
```

Without quotes, `find $dir` would go through the folder you're in, and `-delete` would empty that one. If you want to use
`rm`, write `"${dir:?}"`. An empty or missing variable then ends the script before `rm` starts:

```run
echo rm -rf "${dir:?}"/*
```

```output
-bash: dir: parameter null or not set
```

## In a script

```sh
cache=/srv/shop/cache
[ -d "$cache" ] || exit 1
find "$cache" -mindepth 1 -delete
```

If a program is using the folder, stop it before, or delete only what is old: `-type f -mtime +7 -delete` leaves every
file that was changed in the last week. That's also the right way for `/tmp`, where running programs keep files.

## Usual mistakes

- **A space too many.** `rm -rf cache/ *` deletes `cache`, and then everything in the folder you're in.
- **Nothing happens, and the folder is a link.** `find` doesn't follow it. With a slash at the end, it does:
  `find cache/ -mindepth 1`.
- **`rm -r cache; mkdir cache`** makes a new folder that belongs to you. The web server that wrote there before may not
  write into it now.
- **`cannot delete …: Permission denied`**: you need write permission in the folder that contains the file.
