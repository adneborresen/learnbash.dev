---
title: find, step by step
description: "Learn find on one small folder: by name, size and age, leaving folders out, lists of your own, running commands, and deleting without regret."
category: Understand the shell
keywords: [find tutorial, learn find, find examples, find command linux, find -exec, find -prune, exclude folder find, find -printf, find -mtime, find -newermt, find xargs, find delete files]
related: [commands/find, guides/safe-loops-over-files, howto/delete-old-files, howto/biggest-files-and-folders, commands/xargs]
exercises: [the-big-ones, but-not-those, do-it-to-each, clear-out-the-old]
setup: |
  allow_sudo
  mkdir -p shop/backup shop/cache shop/drafts shop/logs shop/photos shop/private
  printf 'DB_PASSWORD=change-me\n' > shop/.env
  printf '#!/bin/bash\necho "shop started"\n' > shop/start.sh
  printf '<h1>Lamps and more</h1>\n' > shop/index.html
  head -c 3000000 /dev/zero > shop/backup/shop-2025.tar.gz
  head -c 1500000 /dev/zero > shop/backup/shop-2026.tar.gz
  printf '<h1>Home</h1>\n' > shop/cache/home.html
  printf '<h1>Lamps</h1>\n' > shop/cache/lamps.html
  printf 'GET /lamps\n' > shop/logs/access.log
  printf 'GET /old\ntimeout\n' > shop/logs/access.log.1
  : > shop/logs/error.log
  head -c 1200000 /dev/zero > 'shop/photos/desk lamp.jpg'
  head -c 700000 /dev/zero > shop/photos/Shelf.JPG
  head -c 90000 /dev/zero > shop/photos/sofa.png
  printf 'Ada;3100\n' > shop/private/salaries.csv
  ln -s logs/access.log shop/latest.log
  touch -d 2025-11-30 shop/photos/Shelf.JPG
  touch -d 2025-12-31 shop/backup/shop-2025.tar.gz
  touch -d 2026-01-10 shop/.env shop/start.sh
  touch -d 2026-01-31 shop/private/salaries.csv
  touch -d 2026-02-14 'shop/photos/desk lamp.jpg' shop/photos/sofa.png
  touch -d 2026-02-28 shop/logs/access.log.1
  touch -d '2026-03-01 03:30' shop/backup/shop-2026.tar.gz
  touch -d 2026-03-02 shop/index.html shop/cache/*.html shop/logs/error.log
  touch -d '3 days ago' shop/logs/access.log
  chmod 666 shop/.env
  chmod 755 shop/start.sh
  chmod 000 shop/private
---

`find` walks through a folder and everything below it, asks each file the questions you give it, and prints those that fit. The
[find page](/commands/find/) is for looking things up, and further down there are [ten ready lines](#ten-lines-to-take-with-you) to copy.
This guide starts at the beginning and ends with files being deleted safely, always in the same folder:

```run
tree -a shop
```

```output
shop
├── .env
├── backup
│   ├── shop-2025.tar.gz
│   └── shop-2026.tar.gz
├── cache
│   ├── home.html
│   └── lamps.html
├── drafts
├── index.html
├── latest.log -> logs/access.log
├── logs
│   ├── access.log
│   ├── access.log.1
│   └── error.log
├── photos
│   ├── Shelf.JPG
│   ├── desk lamp.jpg
│   └── sofa.png
├── private  [error opening dir]
└── start.sh

7 directories, 14 files
```

There's a bit of everything in it: a hidden file, a name with a space, a link, an empty folder, and one that you may not open.

## 1. Everything

Without questions, `find` prints all it meets, one path per line:

```run
find shop/logs | sort
```

```output
shop/logs
shop/logs/access.log
shop/logs/access.log.1
shop/logs/error.log
```

- First comes **where** to look. A dot is the current folder: `find . …`.
- The folder itself belongs to the result, and so do hidden files, which `ls` and `*` leave out.
- `find` prints in the order in which the disk hands out the names. `sort` is only there to make the list easy to read.

And the whole shop? Here only the number of lines:

```run
find shop | wc -l
```

```output
find: ‘shop/private’: Permission denied
21
```

The message isn't an error in your command. `find` couldn't look into one folder, says so, and goes on. All the rest is in the result. (Its
exit status is 1 then, which ends a script with `set -e`.) When you search the whole machine, there are pages of such messages. They don't go
through the pipe, so you can throw them away:

```run
find shop 2> /dev/null | wc -l
```

```output
21
```

So `find / -name nginx.conf 2> /dev/null` looks for a file everywhere. If you need to see into those folders as well, use
`sudo find …`. This one is your own, so you can also open it. Then the message is gone for the rest of this guide:

```run
chmod 700 shop/private
```

## 2. By name

```run
find shop -name '*.log' | sort
```

```output
shop/latest.log
shop/logs/access.log
shop/logs/error.log
```

`*` stands for any text, `?` for one character. The pattern has to fit the **whole** name, so `access.log.1` isn't there. It's a
[wildcard](/guides/wildcards-and-regular-expressions/), as with `ls`, not a regular expression.

**The quotes are part of it.** Without them, the shell replaces `*.log` by the names in the current folder before `find` starts. Sometimes
that ends in an [error](/errors/paths-must-precede-expression/), sometimes in a result that is wrong without a word.

`-iname` ignores upper and lower case:

```run
find shop -iname '*.jpg' | sort
```

```output
shop/photos/Shelf.JPG
shop/photos/desk lamp.jpg
```

`-name` sees only the last part of the path. For a folder on the way, there's `-path`: `find shop -path '*/logs/*'`.

## 3. By kind

`-type f` finds files, `-type d` folders, `-type l` links. Tests one after the other must **all** fit:

```run
find shop -type l
find shop -name '*.log' -type f | sort
```

```output
shop/latest.log
shop/logs/access.log
shop/logs/error.log
```

The first line is the link, the other two are the log files without it. Get used to `-type f`, above all when something is going to
happen to the files.

`-empty` finds files without contents, and folders with nothing in them:

```run
find shop -empty | sort
```

```output
shop/drafts
shop/logs/error.log
```

## 4. By size

`+` means more than, `-` less than. This goes for all tests with numbers.

```run
find shop -type f -size +1M | sort
```

```output
shop/backup/shop-2025.tar.gz
shop/backup/shop-2026.tar.gz
shop/photos/desk lamp.jpg
```

The units are `c` for bytes, `k`, `M` and `G`, with `k` small and the other two large: `+1m` is an error. Without a unit, `find` counts in
blocks of 512 bytes, which is hardly ever what you want. Now the small files, less than 1 MiB:

```run
find shop -type f -size -1M
```

```output
shop/logs/error.log
```

That's only the empty file, although most of them are tiny. `find` counts in the unit you name, and rounds **up**: 20 bytes are 1M,
and that isn't less than 1. Name a smaller unit, and the result is as expected:

```run
find shop -type f -size -1024k | wc -l
```

```output
11
```

| Test | Finds files of |
|---|---|
| `-size +1M` | more than 1 MiB |
| `-size -1M` | 0 bytes |
| `-size -1024k` | up to 1023 KiB |
| `-size +500k -size -2048k` | something between the two |

## 5. By age

`-mtime` counts days since the last change, `-mmin` minutes:

```run
find shop -type f -mtime -7
echo '<p>New: shelves</p>' >> shop/index.html
find shop -type f -mmin -5
```

```output
shop/logs/access.log
shop/index.html
```

The first `find` shows what has changed in the last 7 days, the second what has changed in the last 5 minutes. After an update that broke
something, that's often the quickest question.

Parts of days are cut off. A file that is 30 and a half days old counts as 30, so `-mtime +30` begins at 31 days. `-mtime 0` is the last
24 hours, and `-mtime 7`, without a sign, between 7 and 8 days.

When you think in dates, use `-newermt`: changed after this moment. With a `-not` in front, it's "not after". Together they are a period, here
February:

```run
find shop -type f -newermt 2026-02-01 -not -newermt 2026-03-01 | sort
```

```output
shop/logs/access.log.1
shop/photos/desk lamp.jpg
shop/photos/sofa.png
```

It takes everything that [`date -d`](/guides/dates-and-times/) understands, such as `'2 hours ago'` or `'2026-03-01 14:30'`. One trap:
`today` means this very second. For "since midnight", write `-newermt "$(date +%F)"`.

All of this is about the last change, not the day on which the file was made. A copy has the date of the copying.

## 6. By owner and permissions

The backups are made by a job that runs as root. So let them belong to it, and look for them:

```run
sudo chown root shop/backup/*
find shop -user root | sort
```

```output
shop/backup/shop-2025.tar.gz
shop/backup/shop-2026.tar.gz
```

More often you want the opposite, what does **not** belong to you: `find . -not -user "$USER"`. That's what is left behind when
something was started with `sudo` once.

`-perm` looks at the permissions. With `-` in front, it means "at least these":

```run
find shop -type f -perm -o+w
find shop -type f -perm -u+x
```

```output
shop/.env
shop/start.sh
```

The first one is a real problem: the file with the password, and everybody (`o`, others) may write to it (`w`). The second shows what its
owner can run (`x`).

| Test | Finds |
|---|---|
| `-perm 644` | exactly these permissions |
| `-perm -g+w,o+w` | the group **and** the others may write |
| `-perm /g+w,o+w` | the group **or** the others may write |

What the letters and numbers mean is in the guide about [permissions](/guides/permissions/).

## 7. How deep

```run
find shop -maxdepth 1 -type f | sort
find shop -mindepth 1 -maxdepth 1 -type d | sort
```

```output
shop/.env
shop/index.html
shop/start.sh
shop/backup
shop/cache
shop/drafts
shop/logs
shop/photos
shop/private
```

`-maxdepth 1` stays in the folder, `2` goes one further. `-mindepth 1` leaves out `shop` itself. Both stand directly after the folder,
in front of the tests.

## 8. Leave a folder out

The pages of the shop, but not the copies in the cache. This is the form that's easy to remember:

```run
find shop -name '*.html' -not -path '*/cache/*'
```

```output
shop/index.html
```

The folder `cache` itself still counts: without the `-name`, it would be in the list, but nothing below it. And `find` still walks through the
whole cache, and throws away what it finds there. With a hundred thousand files in it, that takes time. `-prune` means "don't go in there":

```run
find shop -name cache -prune -o -name '*.html' -print
```

```output
shop/index.html
```

It looks odd, but can be read aloud. `-o` means "or else":

| Part | Read |
|---|---|
| `-name cache -prune` | Is it called `cache`? Then don't go in, and you're done with it. |
| `-o` | Or else: |
| `-name '*.html' -print` | is it called something with `.html`? Then print it. |

So the form is always **what to skip, `-prune -o`, what you're looking for, `-print`**. If the last word is missing, the skipped folder is in
the list as well:

```run
find shop -name cache -prune -o -name '*.html' | sort
```

```output
shop/cache
shop/index.html
```

For several folders, put them in parentheses, as in the next step: `find . \( -name .git -o -name node_modules \) -prune -o -type f -print`.

## 9. And, or, not

"And" needs no sign. `-o` is "or", `-not` or `!` turns round the test behind it. Which pictures are larger than 1 MiB?

```run
find shop -iname '*.jpg' -o -iname '*.png' -size +1M | sort
```

```output
shop/photos/Shelf.JPG
shop/photos/desk lamp.jpg
```

`Shelf.JPG` has only 700,000 bytes. "And" binds more tightly than "or", so the size counted for the `.png` files alone. Parentheses put that right:

```run
find shop \( -iname '*.jpg' -o -iname '*.png' \) -size +1M
```

```output
shop/photos/desk lamp.jpg
```

The backslashes are for the shell, which would take the parentheses for its own. There must be a space on both sides of each.

Except in the form with `-prune`, put parentheses around every `-o`, above all when `-delete` or `-exec` follows. Without them, those belong
only to the last part.

## 10. A list of your own

`-printf` prints what you want to know, in the form you want. `find` doesn't sort, but a line that begins with a date or a size is easy to
[`sort`](/commands/sort/):

```run
find shop -type f -printf '%TY-%Tm-%Td %8s %P\n' | sort | head -n 4
```

```output
2025-11-30   700000 photos/Shelf.JPG
2025-12-31  3000000 backup/shop-2025.tar.gz
2026-01-10       22 .env
2026-01-10       32 start.sh
```

| Part | Is |
|---|---|
| `%p`, `%P` | the path, the path without the starting folder |
| `%f`, `%h` | the name alone, the folder it's in |
| `%s` | the size in bytes; `%8s` makes the column 8 characters wide |
| `%TY-%Tm-%Td`, `%TH:%TM` | the date and the time of the last change |
| `%u`, `%m` | the owner, the permissions as a number |
| `\n` | the end of the line, which `-printf` doesn't add by itself |

The three largest files, and the three folders with the most files in them:

```run
find shop -type f -printf '%s %p\n' | sort -rn | head -n 3
find shop -type f -printf '%h\n' | sort | uniq -c | sort -rn | head -n 3
```

```output
3000000 shop/backup/shop-2025.tar.gz
1500000 shop/backup/shop-2026.tar.gz
1200000 shop/photos/desk lamp.jpg
      3 shop/photos
      3 shop/logs
      3 shop
```

For a quick look, `-ls` at the end prints the details like `ls -l`.

## 11. Run a command

After `-exec` comes a command, and `{}` stands for what was found. The end decides how often it runs:

```run
find shop/photos -type f -exec echo I got {} \;
find shop/photos -type f -exec echo I got {} +
```

```output
I got shop/photos/…
I got shop/photos/…
I got shop/photos/…
I got shop/photos/… shop/photos/… shop/photos/…
```

- **`\;` runs it once for each file.** For commands that take one file, or when something has to follow after the `{}`: `-exec cp {} {}.bak \;`.
- **`+` runs it once with all of them**, or with as many as fit. That's much faster. The `{}` must come last, directly before the `+`.

Names with spaces are safe in both. `wc` can add up only when it gets all files at once:

```run
find shop/photos -type f -exec wc -c {} + | sort -n
```

```output
  90000 shop/photos/sofa.png
 700000 shop/photos/Shelf.JPG
1200000 shop/photos/desk lamp.jpg
1990000 total
```

Several commands, a pipe or a variable need a shell. Start one, and give it the names as arguments:

```run
find shop/photos -type f -exec bash -c '
  for file; do
    name=${file##*/}
    echo "$name becomes ${name,,}"
  done
' bash {} + | sort
```

```output
Shelf.JPG becomes shelf.jpg
desk lamp.jpg becomes desk lamp.jpg
sofa.png becomes sofa.png
```

`for file` without `in` goes through the arguments. The word `bash` in front of `{}` fills `$0`, which isn't one of them. Never write the
`{}` **inside** the quotes: a name such as `$(reboot).jpg` would be run as a command.

## 12. Hand the names over

In a pipe, `find` separates the names by line ends, and [`xargs`](/commands/xargs/) splits at spaces, too:

```run
find shop -name 'desk*' | xargs ls
```

```output
ls: cannot access 'shop/photos/desk': No such file or directory
ls: cannot access 'lamp.jpg': No such file or directory
```

With `rm` instead of `ls`, that can hit the wrong file. `-print0` puts a zero byte after each name, which no name can contain, and `xargs -0`
splits only there:

```run
find shop -name 'desk*' -print0 | xargs -0 ls
```

```output
'shop/photos/desk lamp.jpg'
```

`-exec … +` does the same and is shorter. `xargs` is worth it when something stands in between, or for several at a time: `xargs -0 -P 4 -n 1 gzip`.

For everything that is longer, use a loop. It runs in your own shell, so variables keep their values:

```run
count=0
while IFS= read -r -d '' file; do
  count=$(( count + 1 ))
  echo "$count. ${file##*/}"
done < <(find shop/photos -type f -print0 | sort -z)
echo "$count photos"
```

```output
1. Shelf.JPG
2. desk lamp.jpg
3. sofa.png
3 photos
```

[Loop over files safely](/guides/safe-loops-over-files/) explains each part of the `while` line.

## 13. Delete in three steps

`-delete` asks nothing, and there's no undo. So begin with a line that does no harm. The cache can go.

**List.** Read the names, all of them:

```run
find shop/cache -type f -name '*.html' | sort
```

```output
shop/cache/home.html
shop/cache/lamps.html
```

**Count**, if the list is long. Is it about as many as you thought?

```run
find shop/cache -type f -name '*.html' | wc -l
```

```output
2
```

**Delete.** Fetch the line back with Arrow up, take off everything from the `|` on, and put `-delete` at the end:

```run
find shop/cache -type f -name '*.html' -delete
find shop/cache
```

```output
shop/cache
```

**At the end** is no question of style. `find` works from left to right. `find shop -delete -name '*.html'` deletes everything there is, and
looks at the names afterwards.

- `-delete` removes a folder only when it's empty.
- It doesn't go together with `-prune`; `find` refuses. Use `-not -path` to leave something out.
- To be asked about each file, take `-ok rm {} \;` instead.
- In a script, put quotes around the folder: `find "$dir" … -delete`. If `dir` is empty, that's an error. Without the quotes, `find` would
  delete in the folder you're in.

## Ten lines to take with you

Change the folder and the names. Those that change something come last. Try them first without the part from `-exec` or `-delete` on.

| Job | Line |
|---|---|
| The ten largest files | `find . -type f -printf '%s %p\n' \| sort -rn \| head` |
| The ten files changed last | `find . -type f -printf '%T+ %p\n' \| sort -r \| head` |
| Changed since midnight | `find . -type f -newermt "$(date +%F)"` |
| Settings that contain a text | `find /etc -name '*.conf' -exec grep -l 8080 {} + 2> /dev/null` |
| Empty folders | `find . -type d -empty` |
| Links that lead nowhere | `find . -xtype l` |
| Files that everybody may change | `find . -type f -perm -o+w` |
| The usual permissions for a website's files | `find site -type f -exec chmod 644 {} +` |
| Compress logs older than a week | `find logs -name '*.log' -mtime +7 -exec gzip {} +` |
| Delete backups older than 30 days | `find backup -name '*.tar.gz' -mtime +30 -delete` |

If backups may stop being made without anybody noticing, [keep the newest five](/howto/delete-old-files/) instead, however old they are.

## On a Mac

The Mac's `find` is another program with nearly the same tests. `-iname`, `-newermt`, `-prune`, `-print0`, `-delete` and `-exec … +` are all
there. These are different:

- **`-printf` is missing.** Let `stat` print: `find . -type f -exec stat -f '%z %N' {} +` gives the size and the path.
- **The folder is required.** On Linux, `find -name '*.log'` means the current one. `find . -name '*.log'` works on both.
- **Sizes with a unit aren't rounded.** `-size -1M` finds the small files there.
- **`-perm /o+w` is written with a plus there:** `-perm +o+w`. The form with the minus is the same on both.
- **Links that lead nowhere:** there's no `-xtype`. `find -L . -type l` finds them on both.

`brew install findutils` brings the GNU version, under the name `gfind`.

## When something else is enough

- **One folder, by name:** `ls shop/photos/*.png`. The shell finds the names itself.
- **An overview:** [`tree`](/commands/tree/).
- **A file somewhere on the whole machine:** [`locate`](/commands/locate/) answers at once, from a list that is made once a day.
- **A text in files:** `grep -r timeout shop`. `find` looks at files from outside.
- **Often, and for typing by hand:** `fd` is a newer program that you install yourself. `fd lamp` finds everything below with `lamp` in its name.
  It leaves out hidden files and what Git ignores, which is comfortable, and a surprise when you look for just that. On Debian and Ubuntu it's called
  `fdfind`.

In scripts, stay with `find`. It's on nearly every machine.

## If it doesn't do what you expect

- **Nothing is found.** Take off the tests from the right, one by one, until something appears. The one you took off last doesn't fit.
- **Nothing is found, and the folder is a link.** `find latest` looks only at the link itself. `find latest/`, with a slash, goes in.
- **Too much is found.** There's an `-o` without parentheses, or `-type f` is missing.
- **`-name 'logs/*.log'` never fits.** A name has no slash, and newer versions warn about it. Use `-path '*/logs/*.log'`.
- **``missing argument to `-exec'``**: the end is missing. It's `\;` with the backslash, or `{} +`.
- **`paths must precede expression`**: the pattern has no quotes. The other causes are on
  [a page of their own](/errors/paths-must-precede-expression/).
