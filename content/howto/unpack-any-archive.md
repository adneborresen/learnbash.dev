---
title: How do I unpack a .tar.gz, .zip or other archive?
description: The right command for every kind of archive, how to look inside first, and a small function that picks the command for you.
category: Files and folders
keywords: [extract tar.gz, unzip, open archive, untar, extract tar.xz, tgz, decompress, extract any archive, unpack zip linux, 7zip, unpack 7z, open tar.gz, open zip file]
related: [commands/tar, commands/zip, commands/gzip, commands/xz]
exercises: [look-before-you-unpack, one-file-from-the-archive]
setup: |
  mkdir -p work/photos
  printf 'a\n' > 'work/photos/desk lamp.jpg'
  printf 'b\n' > work/photos/shelf.jpg
  printf 'lamp;24.90\n' > prices.csv
  tar -C work -cJf photos.tar.xz photos
  gzip prices.csv
  rm -r work
  base64 -d > samples.zip <<'EOF'
  UEsDBAoAAAAAAABQYVxjqlJGCQAAAAkAAAAQAAAAd2FsbCBjb2xvdXJzLnR4dHJlZApibHVlClBL
  AwQKAAAAAAAAUGFcLMLIbQQAAAAEAAAACAAAAHdvb2QudHh0b2FrClBLAQIeAwoAAAAAAABQYVxj
  qlJGCQAAAAkAAAAQAAAAAAAAAAEAAACkgQAAAAB3YWxsIGNvbG91cnMudHh0UEsBAh4DCgAAAAAA
  AFBhXCzCyG0EAAAABAAAAAgAAAAAAAAAAQAAAKSBNwAAAHdvb2QudHh0UEsFBgAAAAACAAIAdAAA
  AGEAAAAAAA==
  EOF
---

```sh
tar -xf photos.tar.gz     # also .tgz .tar.xz .tar.bz2 .tar
unzip samples.zip
gunzip prices.csv.gz      # one file, not an archive
```

`tar` finds out by itself how the archive was compressed. The files land in the folder you're in. `tar` replaces files
with the same names there without asking; `unzip` asks. So look inside first, and unpack into a folder of its own.

## Look first

```run
tar -tf photos.tar.xz
```

```output
photos/
photos/shelf.jpg
photos/desk lamp.jpg
```

Here all names begin with the same folder, `photos/`. If they don't, the files would land among yours. For a zip file
it's `unzip -l samples.zip`.

## Into its own folder

`-C` names the folder for `tar`; it must exist. For `unzip` it's `-d`:

```run
mkdir holiday
tar -xf photos.tar.xz -C holiday
unzip -q samples.zip -d samples
ls holiday/photos samples
```

```output
holiday/photos:
'desk lamp.jpg'   shelf.jpg

samples:
'wall colours.txt'   wood.txt
```

## The command for each ending

| Ending | Command |
|---|---|
| `.tar.gz` `.tgz` `.tar.xz` `.tar.bz2` `.tar.zst` | `tar -xf FILE` |
| `.zip` | `unzip FILE` |
| `.gz` | `gunzip -k FILE` |
| `.xz` | `unxz -k FILE` |
| `.bz2` | `bunzip2 -k FILE` |
| `.7z` | `7z x FILE` |
| `.rar` | `unrar x FILE` |

Without `-k`, the compressed file is gone afterwards. `7z` and `unrar` have to be installed on most systems, and often
`unzip` too.

## A function that knows them

Put it into `~/.bashrc`. It makes a folder with the archive's name and unpacks there:

```run
unpack() {
  local dir=${1%.*}
  dir=${dir%.tar}
  mkdir -- "$dir" || return
  case $1 in
    *.zip) unzip -q "$1" -d "$dir" ;;
    *.tar | *.tar.* | *.tgz) tar -xf "$1" -C "$dir" ;;
    *) echo "unpack: don't know $1" >&2; rmdir -- "$dir"; return 1 ;;
  esac
}
unpack photos.tar.xz
ls photos
```

```output
photos
```

If the folder exists already, `mkdir` fails, and nothing is overwritten.

## Usual mistakes

- **`gunzip` for a `.tar.gz`** leaves a `.tar`. Unpack that with `tar -xf`, or use `tar -xf` from the beginning.
- **`This does not look like a tar archive`** for a download: it's often an error page. Look with `head -c 200 FILE`.
- **`Archive is compressed. Use -z option`**: in a pipe, `tar` has to be told: `curl -L ADDRESS | tar -xz`, or `-xJ` for
  `.tar.xz`.
- **`xz: Cannot exec`**: the program for this compression is missing. Install the package `xz-utils`, on some systems
  called `xz`.
- **Only one file is needed.** Name it as the list shows it: `tar -xf photos.tar.xz photos/shelf.jpg`.
