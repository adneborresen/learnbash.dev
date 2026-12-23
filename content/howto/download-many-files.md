---
title: How do I download many files?
description: Download a list of addresses with xargs and curl, or numbered files with one command, several at once, and continue where it stopped.
category: Network
keywords: [bulk download, download list of urls, curl multiple files, wget -i, download numbered files, parallel download, batch download, resume downloads]
related: [commands/curl, commands/wget, commands/xargs, howto/try-again-when-it-fails, commands/sha256sum]
exercises: [ask-the-server, line-by-line]
setup: |
  host_names files.example
  mkdir -p /srv/www
  for month in 01 02 03; do printf 'orders of month %s\n' "$month" > "/srv/www/report-$month.csv"; done
  for n in 1 2 3; do printf 'photo %s\n' "$n" > "/srv/www/photo-$n.jpg"; done
  start_web_server /srv/www 80
  for month in 01 02 09 03; do echo "http://files.example/report-$month.csv"; done > addresses.txt
---

With one address in each line of `addresses.txt`:

```run
cat addresses.txt
xargs -n 1 -P 4 curl -fsSLO --retry 3 < addresses.txt; echo "exit status: $?"
ls
```

```output
http://files.example/report-01.csv
http://files.example/report-02.csv
http://files.example/report-09.csv
http://files.example/report-03.csv
curl: (22) The requested URL returned error: 404
exit status: 123
addresses.txt  report-01.csv  report-02.csv  report-03.csv
```

`xargs` starts `curl` for each address (`-n 1`), up to four at the same time (`-P 4`). `-O` saves each file
under the name at the end of its address. `-f` makes sure that no error page is saved as if it were the file. If
anything went wrong, `xargs` ends with status 123.

Stay with a small number after `-P`. Many servers block visitors who open dozens of connections.

## Numbered files

`curl` can count by itself. Quote the address, so that Bash leaves the brackets alone:

```run
curl -fsSO 'http://files.example/photo-[1-3].jpg'
ls photo-*
```

```output
photo-1.jpg  photo-2.jpg  photo-3.jpg
```

`[01-12]` counts with leading zeros, and `{north,south}` takes one word after the other. The exit status is only that
of the last file. With `--fail-early`, `curl` stops at the first one that fails.

## Continue where it stopped

For a long list, a loop gives you more control. This one skips what's already there, so you can start it again
after an interruption:

```run
cat > fetch-all.sh <<'END'
#!/bin/bash
set -euo pipefail
folder=downloads
mkdir -p "$folder"
failed=0
while IFS= read -r url || [[ -n $url ]]; do
  if [[ -z $url ]]; then continue; fi
  name=${url%%\?*}        # without ?id=7
  name=${name##*/}        # after the last slash
  : "${name:?no file name in $url}"
  if [[ -e $folder/$name ]]; then continue; fi
  echo "$name"
  if curl -fsSL --retry 3 -o "$folder/$name.part" "$url"; then
    mv -- "$folder/$name.part" "$folder/$name"
  else
    failed=$(( failed + 1 ))
  fi
done < "$1"
echo "$failed failed"
(( failed == 0 ))
END
bash fetch-all.sh addresses.txt
bash fetch-all.sh addresses.txt
```

```output
report-01.csv
report-02.csv
report-09.csv
curl: (22) The requested URL returned error: 404
report-03.csv
1 failed
report-09.csv
curl: (22) The requested URL returned error: 404
1 failed
```

Each file is called `.part` until it's complete. So a file with its real name is never half a file. The last line
decides the exit status: the script fails if a file is missing.

## With wget

GNU `wget` reads the list itself, one file after the other. `-c` completes files that were interrupted:

```sh
wget -c -i addresses.txt
```

The small `wget` on Alpine Linux and in many containers has no `-i`.

## Usual mistakes

- **All files have the same name**, for example when every address ends in `/download`. `-O` then writes them
  over each other. Choose the names yourself in a loop.
- **`curl: (3)` and a strange address**: the list was written on Windows, and an invisible character stands at
  the end of each line. [Convert the line endings](/howto/windows-line-endings/) first.
- **The files are tiny web pages.** The site wants a login, or the link leads to a page and not to the file.
  Look inside with `head`.
- **No check whether they're intact.** If the site offers checksums, compare them with
  [`sha256sum -c`](/commands/sha256sum/).
