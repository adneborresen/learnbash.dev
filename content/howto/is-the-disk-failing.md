---
title: How do I know whether a disk is failing?
description: "The signs of a dying disk: I/O errors in dmesg, the few values of smartctl that matter, the self-test, and how to save the data before you test."
category: Programs and the machine
keywords: [smartctl, smartmontools, check disk health linux, "critical medium error", "Input/output error", i/o error dev sda, bad sectors, badblocks, ddrescue, Reallocated_Sector_Ct, Current_Pending_Sector, nvme health]
related: [guides/backups, errors/read-only-file-system, commands/fsck, commands/iostat, commands/dmesg, commands/lsblk, guides/add-a-disk, howto/recover-a-deleted-file]
exercises: []
---

Ask the kernel whether there were errors, and ask the disk itself:

```sh
sudo dmesg -T | grep -iE 'medium error|I/O error'
sudo smartctl -H /dev/sdc
```

```
[Wed Dec 23 17:32:21 2026] critical medium error, dev sdc, sector 368640 op 0x0:(READ) flags 0x0 phys_seg 1 prio class 2
…
SMART overall-health self-assessment test result: PASSED
```

The first line says that the disk `sdc` can't read one of its places any more. **If you see one, copy your data to another disk now, and
test later.** A test reads the whole disk, and that may be the last thing it does. The second line, `PASSED`, is no promise: more below.

`smartctl` belongs to the package `smartmontools`. `lsblk -d -o NAME,SIZE,MODEL` shows the names of your disks. `dmesg` only knows what
happened since the last start. `sudo journalctl _TRANSPORT=kernel -g 'medium error|I/O error'` looks further back.

(This practice machine has no disks. The output comes from an Ubuntu 24.04 server. Its broken disk was a test driver of the kernel, which
pretends to have bad places. The disks that `smartctl` asked were emulated ones, so the numbers of a real disk look different.)

## The signs

- **`Input/output error` for certain files**, such as `md5sum: /mnt/photos/photo-04.jpg: Input/output error`. The others are fine.
- **The disk can suddenly only be read.** On most systems, Linux stops writing after an error:
  [Read-only file system](/errors/read-only-file-system/).
- **The machine stands still for some seconds** when it reads a certain file. The disk tries again and again.
- **A hard disk that clicks or grinds.** Switch it off. Each minute can make it worse.

`medium error` means the disk itself. `I/O error` alone can also be a loose cable, a USB plug, or a lost connection to a storage in the
network.

## What the disk says about itself

Disks count their own errors. This is called SMART. `FAILED` as the answer to `-H` means that the disk has failed already, or expects to
within 24 hours. `PASSED` means little, because many disks die without a warning. So look at the numbers too:

```sh
sudo smartctl -A /dev/sdc
```

```
ID# ATTRIBUTE_NAME          FLAG     VALUE WORST THRESH TYPE      UPDATED  WHEN_FAILED RAW_VALUE
  5 Reallocated_Sector_Ct   0x0003   100   100   036    Pre-fail  Always       -       0
  9 Power_On_Hours          0x0003   100   100   000    Pre-fail  Always       -       1
…
```

These should have a 0 in the last column:

| Line | Means |
|---|---|
| `5 Reallocated_Sector_Ct` | Places that broke and were replaced by spare ones. A few can be fine. If the number grows, replace the disk |
| `197 Current_Pending_Sector` | Places that couldn't be read. What was there may be lost |
| `198 Offline_Uncorrectable` | The same, found by the disk's own test |

`Pre-fail` isn't a warning, only a kind of value. What counts is the column `WHEN_FAILED`: `-` is good, `FAILING_NOW` isn't.

An NVMe disk (a small card on the board, `/dev/nvme0n1`) has another list:

| Line | Means |
|---|---|
| `Critical Warning` | Should be `0x00`. Anything else is what `-H` calls `FAILED` |
| `Media and Data Integrity Errors` | How often data couldn't be read correctly. Should be 0 |
| `Percentage Used` | How much of its planned life is over. It can go above 100, and the disk may still work. Plan a new one |

## Save the data first

If the files can still be read, copy the most important ones to another disk. If there are errors, `ddrescue` copies the whole disk and
leaves the bad places for the end. (On Ubuntu and Debian, the package is called `gddrescue`.) The copy is one large file, in a folder on
**another disk** with enough space for all of it, here `/media/ada/backup`. `lsblk` shows which parts of the broken disk are mounted:
unmount each of them.

```sh
lsblk /dev/sdc
sudo umount /dev/sdc1
cd /media/ada/backup
sudo ddrescue -d -n /dev/sdc disk.img disk.map
sudo ddrescue -d -r3 /dev/sdc disk.img disk.map
```

```
  rescued:  268430 kB,   bad areas:        1,        run time:          0s
pct rescued:   99.99%, read errors:       38,  remaining time:         n/a
```

**First the broken disk, then the copy.** The first run takes what can be read, the second tries the bad places three more times.
`disk.map` remembers what's done, so you can stop with Ctrl+C and go on later. Of our 256 MB, all but 5 kB came back.

You can't unmount the disk that the system runs from. If that's the broken one, start the machine from a live USB stick (one with a Linux
on it that runs from there, such as Ubuntu's installer), and do the same there.

Now open the copy. `losetup` makes the file look like a disk and prints its name, for example `/dev/loop0`. `lsblk` shows its parts, and
`-o ro` opens one only for reading:

```sh
sudo losetup -P -f --show disk.img
lsblk /dev/loop0
sudo mount -o ro /dev/loop0p1 /mnt
```

If the last line fails, repair the copy with [`sudo fsck /dev/loop0p1`](/commands/fsck/), never the broken disk.

## Test a disk

With the data in safety, let the disk test itself. You can go on using it. `-t short` takes some minutes, `-t long` up to several hours.
Type the second line when that time is over. The result should be `Completed without error`:

```sh
sudo smartctl -t short /dev/sdc
sudo smartctl -l selftest /dev/sdc
```

If a disk doesn't know SMART, `sudo badblocks -b 4096 -sv /dev/sdc` reads every place from the outside, prints the numbers of the bad ones,
and ends with `Pass completed, 2 bad blocks found`. **Never add `-w`: it overwrites the whole disk.**

## Be told in time

The service `smartd` from the same package looks at all disks every half hour. In `/etc/smartd.conf`, replace the line that begins with
`DEVICESCAN` by this one, then run `sudo systemctl restart smartmontools` (on Fedora `smartd`):

```
DEVICESCAN -a -m ada@example.com -M test
```

`-M test` sends a test mail for each disk when the service starts. When they have arrived, take these two words out again. The machine
needs the command `mail`, and [a way to send mails](/howto/send-an-email/#why-not-just-mail). Otherwise,
`journalctl -u smartmontools` says `exec: mail: not found`.

## Usual mistakes

- **Waiting until it gets worse.** Replace the disk, and see whether there's still a guarantee.
- **`Unable to detect device type`**, or only `SMART Health Status: OK` and hardly any values: it's a virtual disk. On a rented server, the
  provider looks after the real ones, and Ubuntu doesn't start `smartd` there. For a disk in a USB case, try
  `sudo smartctl -a -d sat /dev/sdc`.
- **`must be 32-bit value`** from `badblocks`: the disk is large, and `-b 4096` is missing.
- **The wrong disk is taken out.** `sdc` can have another name after a restart. Compare the serial number from
  `sudo smartctl -i /dev/sdc`. It's also printed on the disk.
- **No backup, because SMART said `PASSED`.** Only a [backup](/guides/backups/) helps against a disk that dies from one minute to the
  next.
