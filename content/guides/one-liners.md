---
title: 30 useful Bash one-liners
description: "Short command lines for everyday jobs, sorted by purpose and explained: find big files, clean up text, read logs, check a server."
category: Write better scripts
keywords: [bash oneliners, bash tricks, snippets, handy commands, find largest files, remove duplicate lines, count occurrences, top ip addresses]
related: [guides/cheat-sheet, commands/find, commands/awk, guides/read-logs, guides/safe-loops-over-files]
exercises: [top-visitor, what-takes-the-space, totals-per-name]
setup: |
  mkdir -p site/img site/old copy
  awk 'BEGIN { for (i = 0; i < 9000; i++) printf "x" }' > site/img/banner.jpeg
  awk 'BEGIN { for (i = 0; i < 4000; i++) printf "y" }' > site/img/lamp.jpeg
  cp site/img/lamp.jpeg site/old/lamp-copy.jpeg
  printf '<h1>Shop</h1>\n<p>Call 555-0100</p>\n' > site/index.html
  printf '<p>Call 555-0100 before noon</p>\n' > site/contact.html
  : > site/old/empty.txt
  ln -s missing.html site/old/start.html
  printf '# shop settings\n\nport=8080\n  # who answers\nmail=ada@shop.test\n' > shop.conf
  printf 'lamp,2\nbookend,5\nlamp,1\ntray,3\nbookend,5\n' > orders.csv
  printf 'lamp\ntray\nbookend\n' > ours.txt
  printf 'tray\ndesk\n' > theirs.txt
  cat > access.log <<'EOF'
  10.0.0.7 - - [05/Mar/2026:09:12:01 +0000] "GET / HTTP/1.1" 200 512
  10.0.0.9 - - [05/Mar/2026:09:14:40 +0000] "GET /lamp HTTP/1.1" 200 900
  10.0.0.7 - - [05/Mar/2026:10:02:13 +0000] "GET /tray HTTP/1.1" 404 120
  10.0.0.7 - - [05/Mar/2026:10:02:19 +0000] "GET /lamp HTTP/1.1" 200 900
  10.0.0.8 - - [05/Mar/2026:10:30:55 +0000] "POST /cart HTTP/1.1" 500 80
  EOF
  mkdir -p www
  printf 'ok\n' > www/index.html
  start_web_server "$LEARNER_HOME/www" 8080
---

Each line solves one job. Change the names and use it, or take it apart to learn from it: run the
part before the first `|`, then add one part at a time. The [explainer](/explain/) takes any of them
apart for you. They're written for Linux: on macOS, some options of `find`, `sed` and `ps` differ.

## Files and folders

**1. The largest files** below this folder. `-printf` prints the size and the name, which are then
sorted by number:

```run
find site -type f -printf '%s %p\n' | sort -rn | head -n 3
```

```output
9000 site/img/banner.jpeg
4000 site/old/lamp-copy.jpeg
4000 site/img/lamp.jpeg
```

**2. The largest folders.** `sort -h` understands sizes such as `12K` and `3M`:

```sh
du -h --max-depth=1 /var 2> /dev/null | sort -rh | head
```

**3. What changed last.** `%TF` is the date of the last change. `sort` puts the newest at the end:

```sh
find . -type f -printf '%TF %TH:%TM  %p\n' | sort | tail
```

**4. How many files of each kind.** `sed` keeps only what comes after the last dot:

```run
find site -type f | sed -n 's/.*\.//p' | sort | uniq -c | sort -rn
```

```output
      3 jpeg
      2 html
      1 txt
```

**5. Files with the same contents.** Equal files have equal checksums. `uniq` compares only the
first 64 characters, the checksum, and `-D` prints all that repeat:

```run
find site -type f -exec sha256sum {} + | sort | uniq -w 64 -D | cut -c 67-
```

```output
site/img/lamp.jpeg
site/old/lamp-copy.jpeg
```

**6. Empty files and broken links**, the usual leftovers:

```run
find site -empty
find site -xtype l
```

```output
site/old/empty.txt
site/old/start.html
```

**7. Keep a copy before you edit.** `{,.bak}` becomes two words, the name and the name with `.bak`:

```run
cp -a shop.conf{,.bak}
ls shop.*
```

```output
shop.conf  shop.conf.bak
```

**8. Change an ending** for all files at once. Put `echo` before `mv` the first time:

```run
for f in site/img/*.jpeg; do mv -n -- "$f" "${f%.jpeg}.jpg"; done
ls site/img
```

```output
banner.jpg  lamp.jpg
```

**9. Compare two folders.** `-q` names the files that differ, without showing how:

```run
cp site/*.html copy && echo "<p>New</p>" >> copy/index.html
diff -rq site copy
```

```output
Only in site: img
Files site/index.html and copy/index.html differ
Only in site: old
```

**10. Make a folder and go into it.** `$_` is the last word of the previous command:

```run
mkdir -p drafts/2026/march && cd "$_" && pwd && cd ~
```

```output
/home/learner/drafts/2026/march
```

## Text

**11. Replace a text in all files that contain it.** Look at the list from `grep -rl` before you add
the second half. `-Z` and `-0` keep names with spaces whole:

```run
grep -rlZ '555-0100' site | xargs -0 sed -i 's/555-0100/555-0199/g'
grep -rh '555' site
```

```output
<p>Call 555-0199</p>
<p>Call 555-0199 before noon</p>
```

**12. Remove repeated lines, keep the order.** `awk` prints a line only when it hasn't been seen
before:

```run
awk '!seen[$0]++' orders.csv
```

```output
lamp,2
bookend,5
lamp,1
tray,3
```

**13. Add up a column**, and **14. add it up for each name**:

```run
awk -F, '{ s += $2 } END { print s }' orders.csv
awk -F, '{ s[$1] += $2 } END { for (n in s) print n, s[n] }' orders.csv |
  sort
```

```output
16
bookend 10
lamp 3
tray 3
```

**15. A settings file without comments and empty lines**, so that you see what really applies:

```run
grep -Ev '^[[:space:]]*(#|$)' shop.conf
```

```output
port=8080
mail=ada@shop.test
```

**16. Lines that are in one file and not in the other.** The second file is the list of patterns
(`-f`), taken as plain (`-F`) whole lines (`-x`):

```run
grep -vxFf theirs.txt ours.txt
```

```output
lamp
bookend
```

**17. All lines on one**, with commas between them:

```run
paste -sd, ours.txt
```

```output
lamp,tray,bookend
```

**18. Lines 2 to 4 of a file**, also of a very large one. `4q` stops there instead of reading on:

```run
sed -n '2,4p;4q' orders.csv
```

```output
bookend,5
lamp,1
tray,3
```

**19. Remove the `\r`** that Windows editors leave at the end of each line:

```sh
sed -i 's/\r$//' script.sh
```

**20. A random password.** 15 random bytes, written as letters, digits, `+` and `/`:

```run
head -c 15 /dev/urandom | base64
```

```output
…
```

## Logs

**21. The most active addresses** in a web server's log. Change `$1` to `$7` for the most wanted
pages:

```run
awk '{ print $1 }' access.log | sort | uniq -c | sort -rn | head -n 2
```

```output
      3 10.0.0.7
      1 10.0.0.9
```

**22. How often each status code** was sent:

```run
awk '{ n[$9]++ } END { for (c in n) print c, n[c] }' access.log | sort
```

```output
200 3
404 1
500 1
```

**23. Requests per hour.** The hour is between the first two colons:

```run
cut -d: -f2 access.log | uniq -c
```

```output
      2 09
      3 10
```

**24. Watch for errors as they happen.** `-F` goes on when the log is replaced by a new one,
`--line-buffered` shows each line at once:

```sh
tail -F app.log | grep --line-buffered -i error
```

**25. The errors of the last hour**, on a server with systemd:

```sh
journalctl -p err --since '1 hour ago'
```

## Machine and network

**26. The processes that use most memory**, in kilobytes:

```sh
ps -eo rss,pid,user,comm --sort=-rss | head
```

**27. Which program listens on this port?** Without `sudo` you only see your own:

```sh
sudo ss -ltnp 'sport = :8080'
```

**28. Only the status code of a website.** `-o` throws the page away, `-w` prints what you ask for:

```run
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8080/
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8080/lamp
```

```output
200
404
```

**29. Wait until a server answers**, for example after a restart. `timeout` keeps it from waiting
for ever:

```run
timeout 60 bash -c \
  'until curl -fs http://localhost:8080/ > /dev/null; do sleep 1; done' \
  && echo "it's up"
```

```output
it's up
```

**30. Try up to three times.** `break` leaves the loop at the first success:

```run
for i in 1 2 3; do curl -fs http://localhost:8080/ && break; sleep 5; done
```

```output
ok
```

## When a one-liner isn't one any more

If you use a line more than twice, give it a name: a function in `~/.bashrc` for you alone, a small
script for others.

```run
topvisitors() {
  awk '{ print $1 }' "$1" | sort | uniq -c | sort -rn | head -n "${2:-10}"
}
topvisitors access.log 1
```

```output
      3 10.0.0.7
```

If you can't read it aloud, write it on several lines, with a comment. The computer doesn't mind.
