---
title: How do I copy a folder without some of its files?
description: Copy a folder but leave out node_modules, .git or all logs, with rsync --exclude, or with tar where rsync is missing.
category: Files and folders
keywords: [cp exclude, copy except, rsync exclude, copy without node_modules, skip folder when copying, exclude directory, copy only certain files]
related: [commands/rsync, commands/cp, commands/tar, howto/compare-two-folders]
exercises: [pack-without-cache, an-exact-copy]
setup: |
  mkdir -p site/pages site/node_modules/menu site/logs
  printf '<h1>Shop</h1>\n' > site/index.html
  printf '<p>About</p>\n' > 'site/pages/about us.html'
  printf 'x\n' > site/node_modules/menu/index.js
  printf 'started\n' > site/debug.log
  printf 'old\n' > site/logs/2025.log
---

```sh
rsync -a --exclude='node_modules/' --exclude='*.log' site/ copy/
```

`cp` can't leave anything out, `rsync` can. `-a` copies all folders inside too and keeps dates and permissions. Give
`--exclude` as often as you need, with the pattern in quotes. Both folders end in a slash: "what is in `site` goes into
`copy`".

`-n` only shows what would be copied, together with `-v`:

```run
rsync -avn --exclude='node_modules/' --exclude='*.log' site/ copy/
```

```output
sending incremental file list
created directory copy
./
index.html
logs/
pages/
pages/about us.html

sent …
total size is … (DRY RUN)
```

If that's right, run it without the `n`:

```run
rsync -a --exclude='node_modules/' --exclude='*.log' site/ copy/
find copy -type f | sort
```

```output
copy/index.html
copy/pages/about us.html
```

## What a pattern matches

| Pattern | Leaves out |
|---|---|
| `*.log` | every file with this ending, in all folders |
| `node_modules/` | every folder with this name, wherever it is |
| `/logs/` | only the folder `logs` directly in `site` |
| `/logs/*` | what is in it, but not the folder itself |

## Copy only certain files

Allow all folders and the files you want, and leave out everything else. The first pattern that matches counts, so the
order matters. `-m` drops folders that would be empty:

```run
rsync -am --include='*/' --include='*.html' --exclude='*' site/ pages/
find pages | sort
```

```output
pages
pages/index.html
pages/pages
pages/pages/about us.html
```

## Without rsync

`tar` is on nearly every machine. The first `tar` packs, the second unpacks at once in the other folder:

```run
mkdir copy2
tar -C site --exclude='node_modules' --exclude='*.log' -cf - . |
  tar -C copy2 -xf -
find copy2 -type f | sort
```

```output
copy2/index.html
copy2/pages/about us.html
```

## Usual mistakes

- **The copy is one folder too deep**, `copy/site`: the slash after `site` is missing.
- **The files are still in the copy.** `--exclude` doesn't delete what an earlier copy brought there. With `--delete`,
  `rsync` leaves such files alone too; `--delete-excluded` removes them. Look with `-n` first.
- **A pattern with the source's name**, `--exclude='site/logs'`, matches nothing here. With `site/` as the source, paths
  begin inside it: `--exclude='/logs/'`.
