---
title: dd
description: Copies raw data block by block, for disk images and test files, and overwrites without asking.
category: Archives and copies
keywords: [write iso to usb, disk image, clone disk, create test file, bootable usb, copy raw data]
usage: dd if=INPUT of=OUTPUT [bs=SIZE] [count=NUMBER] [OPERAND]...
options: []
related: [commands/lsblk, commands/cp, commands/pv, commands/df, commands/sha256sum]
exercises: []
setup: |
  printf 'SHOPDATA1 header, then the records\n' > export.bin
---

## Before you press Enter

`dd` writes to whatever you name after `of=`, without a question and without an undo. If that is a
disk, the disk's contents are gone. Always find the right name first:

```sh
lsblk
```

Look at the sizes and at where each disk is mounted. Compare the list before and after you plug the
stick in: the new entry is the one.

## How it's written

`dd` has no options with dashes. Its settings are `name=value`, without spaces around the `=`:

| Setting | Meaning |
|---|---|
| `if=FILE` | input file: read from here |
| `of=FILE` | output file: write to here |
| `bs=4M` | block size: how much to copy at a time |
| `count=10` | copy only this many blocks |
| `skip=5` | leave out this many blocks at the start of the input |
| `seek=5` | leave this many blocks at the start of the output untouched |
| `status=progress` | show how far it is |
| `conv=fsync` | finish only when the data is really on the disk |
| `conv=notrunc` | don't cut off the rest of an existing output file |

## Create a file of a certain size

Useful to test a disk limit or an upload. `/dev/zero` delivers endless zeros:

```run
dd if=/dev/zero of=/tmp/test.img bs=1M count=5
```

```output
5+0 records in
5+0 records out
5242880 bytes (5.2 MB, 5.0 MiB) copied, …
```

`5+0` means five complete blocks and no partial one. `head -c 5M /dev/zero > /tmp/test.img` does the
same, and `truncate -s 5M FILE` makes a file of that size without writing anything.

## Take a piece of a file

`skip` and `count` cut a piece out of the middle. With `bs=1` they count bytes:

```run
dd if=export.bin bs=1 skip=10 count=6 status=none; echo
```

```output
header
```

Without `of=`, the data goes to the screen. `status=none` hides the summary.

## Write an image to a USB stick

Everything on the stick is replaced. Use the whole device (`/dev/sdX`), not a partition
(`/dev/sdX1`), and take the letter from `lsblk`. [Install Linux](/guides/install-linux/#write-the-usb-stick) shows how to find the right one:

```sh
sudo umount /dev/sdX1
sudo dd if=debian.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

The other way round, `if=/dev/sdX of=stick.img` saves the stick as a file. Such an image is as large
as the whole stick, full or not.

`cp debian.iso /dev/sdX` followed by `sync` does the same work. `dd` is common in instructions
because it can show progress and copy an exact part.

## Usual mistakes

- **`if` and `of` swapped**, or the wrong letter. Read the line once more before you press Enter.
- **No `count` with `/dev/zero`.** It never ends by itself and fills the disk.
- **It seems to hang.** Without `status=progress` it stays silent until the end. From another
  terminal, `sudo pkill -USR1 -x dd` makes a running `dd` print how far it is. On macOS that ends it;
  press Ctrl+T there.
- **Very slow copies.** The default block size is only 512 bytes. Use `bs=1M` or `bs=4M`.
- **`bs=1m`** is for macOS; Linux wants a capital `M`.
