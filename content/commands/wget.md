---
title: wget
description: Downloads files from the web, and can continue an interrupted download.
category: Network
keywords: [download file, resume download, download website, mirror site, save url, download from terminal, wget vs curl, curl or wget]
usage: wget [OPTION]... URL...
options:
  - flags: ["-O", "--output-document"]
    arg: FILE
    text: Save under this name, replacing an existing file; - prints it instead.
  - flags: ["-q", "--quiet"]
    text: Show no progress and no messages.
  - flags: ["-o", "--output-file"]
    arg: FILE
    text: Write wget's own messages to this file, not the download.
  - flags: ["-c", "--continue"]
    text: Continue a download that was interrupted.
  - flags: ["-P", "--directory-prefix"]
    arg: FOLDER
    text: Save the files in this folder.
  - flags: ["--spider"]
    text: Only check whether the address exists, without downloading it.
  - flags: ["-S", "--server-response"]
    text: Show the headers that the server sends.
  - flags: ["-T", "--timeout"]
    arg: SECONDS
    text: Give up waiting for the server after this many seconds.
  - flags: ["--header"]
    arg: LINE
    text: "Send this header, such as 'Accept: application/json'."
  - flags: ["-U", "--user-agent"]
    arg: NAME
    text: Tell the server that you are this program or browser.
  - flags: ["-i", "--input-file"]
    arg: FILE
    text: Download all addresses listed in this file. Only GNU wget has it.
  - flags: ["-r", "--recursive"]
    text: Follow the links and download those pages as well. Only GNU wget has it.
  - flags: ["-nc", "--no-clobber"]
    text: Skip files that you already have. Only GNU wget has it.
  - flags: ["-p", "--page-requisites"]
    text: Also download the images and styles that a page needs. Only GNU wget has it.
  - flags: ["-k", "--convert-links"]
    text: Change the links in saved pages so that they work without a connection. Only GNU wget has it.
  - flags: ["-np", "--no-parent"]
    text: With -r, stay below the folder where you started. Only GNU wget has it.
  - flags: ["-l", "--level"]
    arg: NUMBER
    text: With -r, follow links only this many steps deep. Only GNU wget has it.
  - flags: ["-b", "--background"]
    text: Go on in the background and write the messages to wget-log. Only GNU wget has it.
  - flags: ["--no-check-certificate"]
    text: Accept an invalid certificate. Anybody in between can then read and change the data.
related: [commands/curl, commands/sha256sum, commands/tar, errors/could-not-resolve-host]
exercises: []
setup: |
  host_names files.example
  mkdir -p /srv/www
  printf 'desk lamp,29\noffice chair,89\nstanding desk,199\n' > /srv/www/prices.csv
  printf '{"version":"2.4.1"}\n' > /srv/www/latest.json
  start_web_server /srv/www 80
---

## Download a file

```run
wget -q http://files.example/prices.csv
ls
```

```output
prices.csv
```

The name comes from the end of the address. `-q` hides the messages; without it, you see the
connection and a progress bar, which is what you want for a large file. `files.example` is a small web
server on this practice machine, which has no internet.

## Choose the name

```run
wget -q -O march.csv http://files.example/prices.csv
wc -l march.csv
```

```output
3 march.csv
```

That's a capital `O`. The small `-o` is something else: it writes `wget`'s own messages to a file.
`-O` replaces an existing file without asking.

With `-` as the name, the content goes to the screen or into a pipe:

```run
wget -qO- http://files.example/latest.json | cut -d '"' -f 4
```

```output
2.4.1
```

## Continue where it stopped

Start the same command again with `-c` in the same folder. `wget` asks the server only for the missing
part:

```sh
wget -c https://download.example.org/debian.iso
```

## Is it there?

```run
wget -q --spider http://files.example/prices.csv && echo "it's there"
wget --spider http://files.example/orders.csv
```

```output
it's there
Connecting to files.example (127.0.0.1:80)
wget: server returned error: HTTP/1.1 404 Not Found
```

## Two programs with this name

Most servers have **GNU wget**. This practice machine, like Alpine Linux and many containers, has the
small one from BusyBox. The examples up to here work in both. What differs:

| | GNU wget | BusyBox wget |
|---|---|---|
| The file exists already | saves as `prices.csv.1` | stops with "File exists" |
| After a broken connection | tries again, up to 20 times | stops |
| `-P FOLDER` | creates the folder | needs an existing folder |
| `-r`, `-i`, `-b`, `-p`, `-k`, `--limit-rate` | yes | "unrecognized option" |
| `-nc` | keeps the file you have | ignored, stops with "File exists" |

`wget --help` shows which one you have.

## A page with everything it needs

With GNU wget, this saves a page with its images and styles, so that you can read it without a
connection:

```sh
wget -p -k https://www.example.org/guide.html
```

Files that come from another machine are left out; `-H` includes them.

`-r` follows links to further pages. Use it carefully: add `-np` to stay below the starting folder,
`-l 2` to go only two links deep and `-w 1` to pause between requests.

## wget or curl?

`wget` is made for downloading: it saves by default and can fetch many files. `curl` prints the answer
and is better for APIs and for testing. Often only one of the two is installed.

## Usual mistakes

- **The address is cut off at `&`**, and the file has a strange name such as `download?id=7`. Quote the
  address, and choose the name with `-O`.
- **`-O` with several addresses** writes them all into one file, one after the other. Use `-P` to choose
  a folder instead.
- **The file is a web page.** The link led to a page with a download button, or to a login.
  `head -n 5 NAME` shows what you really have.
- **`--no-check-certificate`** makes an error message go away together with the protection. On a small
  system, installing the package `ca-certificates` is often the real answer.
