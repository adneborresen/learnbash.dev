---
id: squeeze-the-logs
title: Squeeze the logs
module: storage
concept: "Compressing single files, and reading them while they are compressed"
introduces: ["gzip"]
reuses: ["ls -l", "grep", "*", ">"]
check: state
---

## Story

The logs of the shop grow every month, and nobody reads the old ones, until somebody has a question.
In September, Kwabena began to compress them: `~/logs` has two files that end in `.gz`. Then he forgot
about it.

Today a customer asks what happened to her order 7016. She ordered it in August and sent it back in
December, and nobody knows what else there was in between.

## Goal

**First** compress the logs of September, October and November in `~/logs`, each into a file of its own:
`shop-2026-09.log` becomes `shop-2026-09.log.gz`, and so on. The uncompressed files are gone after that.

- `~/logs/shop.log` is the current log. The shop is still writing to it, so leave it as it is.
- The logs of July and August are compressed already.

**Then** save every line about order 7016 in `~/order-7016.txt`, from all the logs, compressed or not. It
doesn't matter in which order they are, or whether the name of the log is in front.

Don't unpack anything for that.

## Hint 1

One command compresses a file and puts the result in its place. Choose the names carefully, so that it
doesn't get the current log.

For the second part, try the `grep` you know on all the logs first. How many lines does it find, and from
which months?

## Hint 2

`gzip FILE` replaces the file with a smaller `FILE.gz`. It takes several files, and each gets its own
`.gz`.

`grep` can't see the text in a compressed file. `zgrep` can: it is used like `grep`, and reads both kinds.
`zcat FILE.gz` prints a whole compressed file, as `cat` does with a normal one.

## Hint 3

```sh
gzip ~/logs/shop-2026-*.log
zgrep 7016 ~/logs/* > ~/order-7016.txt
```

The pattern `shop-2026-*.log` fits only the old logs that aren't compressed yet. Look at the result with
`ls -lh ~/logs` and `cat ~/order-7016.txt`: you should have seven lines.

## Explanation

**`gzip`** compresses a file and replaces it: afterwards there is only `shop-2026-09.log.gz`. Text such as
logs often shrinks to a fifth, a tenth or even less, because the same words come again and again.

| Command | What it does |
|---|---|
| `gzip FILE` | `FILE` becomes `FILE.gz` |
| `gzip -k FILE` | the same, but keeps the original, too |
| `gunzip FILE.gz` | back again, the same as `gzip -d` |
| `zcat FILE.gz` | prints the contents, the file stays compressed |
| `zless FILE.gz` | reads it page by page |
| `zgrep WORD FILE.gz` | searches in it |

Once the old logs are compressed, a plain `grep 7016 ~/logs/*` finds the two lines in the current log, and
nothing else. It doesn't complain, because for `grep` the compressed files are only bytes that don't match.
That's dangerous: it looks as if there was nothing in August. If a folder has `.gz` files in it, use `zgrep`.

(On a Mac, `zcat` is called `gzcat`.)

`gzip` makes one compressed file out of **each** file. It doesn't collect several in one, and it skips
folders.
That's the job of `tar`: `tar -czf` first collects everything in one archive, then runs `gzip` over it. For
logs, single files are more practical, as you can search or delete one month without touching the others.

Never compress a log that is still being written to. The program has the file open, and it goes on writing
to that file, the inode, even though its name is gone. The new lines end up in a file that nobody can find
any more. On most servers, a program called `logrotate` takes care of this: it gives the old log another name,
tells the program to begin a new one, and compresses the old one later. That's why `/var/log` is usually full
of `.gz` files.

If you did compress it by mistake, `gunzip ~/logs/shop.log.gz` brings it back.
