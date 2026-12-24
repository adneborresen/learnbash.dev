---
title: How do I run a command when a file changes?
description: "Run tests, a script or an import as soon as a file changes: with entr, inotifywait, a systemd path unit, or a small loop that needs no extra program."
category: Programs and the machine
keywords: [watch file for changes, run on file change, entr, inotifywait, inotify-tools, file watcher, watch folder for new files, on save run command, systemd path unit, max_user_watches, incron, watchexec]
related: [commands/watch, howto/repeat-every-few-seconds, syntax/read-lines, guides/run-a-script-as-a-service, commands/make, howto/files-changed-recently]
exercises: []
setup: |
  printf 'lamp,20\nrug,45\n' > prices.csv
---

While you work on something, `entr` is the shortest way. It gets the list of files from a pipe, and runs the command each time you save one
of them:

```sh
ls *.sh | entr ./test.sh
```

For new files that arrive in a folder, use [`inotifywait`](#a-folder-that-gets-new-files). On a server, let
[systemd](#on-a-server-systemd-does-it) do it. If you can't install anything, [a small loop](#without-extra-programs) is enough.

(This practice machine has neither `entr` nor `inotifywait`. We ran those examples in an Ubuntu container, the one with systemd on an
Ubuntu server. The loop runs here.)

## entr: while you work

`sudo apt install entr`, or `brew install entr` on a Mac. It runs the command once at the start, and then after every change. `q` or
Ctrl+C ends it. Here somebody broke `total.sh`, and repaired it:

```
$ ls *.sh | entr ./test.sh
ok
FAILED: total: 15
ok
```

| Option | What it does |
|---|---|
| `-c` | Clears the screen before each run |
| `-r` | For programs that keep running, such as a web server: stops it and starts it again |
| `-s` | Takes a whole line for the shell: `entr -s 'make && ./shop'` |
| `-d` | Ends when there's a new file in the folder. A loop around it can then start again with the new list |
| `-n` | Works without a terminal, for example in a script. Without it: `unable to get terminal attributes` |
| `/_` | In your command, this stands for the file that changed: `entr ./import.sh /_` |

For all folders below: `find . -name '*.sh' | entr ./test.sh`.

## A folder that gets new files

`inotifywait` comes with the package `inotify-tools`, only for Linux. With `-m` it goes on for ever, and prints a line for each event:

```bash
#!/bin/bash
inotifywait -m -q -e close_write,moved_to --format '%f' /srv/import |
  while IFS= read -r name; do
    [[ $name == *.csv ]] || continue
    echo "new: $name, $(wc -l < "/srv/import/$name") lines"
  done
```

```
new: order-1.csv, 1 lines
new: order-2.csv, 2 lines
```

- **`close_write`** comes when a program has finished writing and closes the file. `create` and `modify` come too early: the program that
  wrote `order-2.csv` needed a whole second between the first line and the second.
- **`moved_to`** is for files that somebody moves into the folder.
- **Watch the folder, even if you want only one file.** `sed -i` and some editors write a new file and put it in the place of the old
  one. If you watch the file itself, `DELETE_SELF` is the last thing you hear of it. Compare `$name` in the loop instead.

To wait only once, leave out `-m`: `inotifywait -q -e close_write report.csv && ./send.sh`.

## Without extra programs

Look every second whether the time or the size of the file has changed:

```run
cat > on-change.sh <<'END'
#!/bin/bash
# on-change.sh FILE COMMAND...   runs the command each time the file changes
file=$1; shift
state() { stat -c '%y %s' "$file" 2> /dev/null; }
last=$(state)
while sleep 1; do
  now=$(state) || continue
  if [[ $now != "$last" ]]; then
    last=$now
    "$@"
  fi
done
END
chmod +x on-change.sh
```

Start it in the background, change the file, and see:

```run
./on-change.sh prices.csv wc -l prices.csv &
sleep 2
echo 'desk,120' >> prices.csv; sleep 3
kill $!; sleep 1
```

```output
[1] …
3 prices.csv
[1]+  Terminated …
```

`|| continue` is for the moment in which the file doesn't exist. The loop doesn't know whether the other program has finished writing, so
it's for small files. On a Mac, write `stat -f '%m %z'`.

If the command makes a second file from the first, compare the two. `-nt` means "newer than". With several sources,
[`make`](/commands/make/) decides that better:

```sh
while sleep 2; do
  if [[ prices.csv -nt report.html ]]; then ./make-report.sh; fi
done
```

## On a server, systemd does it

Two files in `/etc/systemd/system` are enough: `import.service`, which [starts your script](/guides/run-a-script-as-a-service/) with
`Type=oneshot`, and `import.path` with the same name:

```
[Path]
PathExistsGlob=/srv/import/*.csv

[Install]
WantedBy=multi-user.target
```

`sudo systemctl enable --now import.path` switches it on, also after a restart. As long as there's a file that fits, systemd starts the
script again. So the script has to work through the folder, and **move each finished file to another folder**. Otherwise systemd starts it
a few times in a row, and gives up with `Start request repeated too quickly`.

- **A file counts as soon as its name is there**, even if only half of it has arrived. Let the other side write `order.csv.part`, and
  rename it at the end with `mv`.
- **`PathChanged=/etc/shop.conf`** is for a single file, such as settings: it starts the service after each change. Don't use it for a
  folder with work in it. A file that arrives while the script is running starts nothing, and stays where it is.

## Limits and usual mistakes

- **The script writes into the folder that it watches**, and starts itself again and again. Ours wrote its log there, and had 146,329
  lines after two seconds. Put logs and results somewhere else.
- **Network folders (NFS, SMB)** report only what this machine itself changes. For the others, use the loop.
- **`upper limit on inotify watches reached!`** Other programs say `No space left on device`, although the disk has room. With `-r`,
  `inotifywait` needs one watch for each folder below. The setting is [`fs.inotify.max_user_watches`](/commands/sysctl/).
- **What changes while `inotifywait` isn't running is lost.** So let the script look through the folder once at the start.
- **`entr: exec bash total.sh; date: No such file or directory`**: for a whole line in quotes, `-s` is missing.
- **`entr: No regular files to watch`**: the pipe was empty. Is the pattern right?
