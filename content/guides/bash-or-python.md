---
title: Bash or Python?
description: "When a Bash script is the right choice and when another language is: signs to look for, one task in both, and how to use them together."
category: Write better scripts
keywords: [bash vs python, when to use bash, shell script vs python, rewrite bash script, limits of bash, python venv, pip install, oop, object oriented bash, run python script]
related: [guides/script-template, guides/which-text-tool, guides/pitfalls, guides/test-your-scripts]
exercises: [release-check, stock-report]
setup: |
  mkdir -p photos/july photos/august
  printf 'a' > photos/july/beach.jpg
  printf 'b' > photos/july/boat.JPG
  printf 'c' > photos/august/tent.jpg
  printf 'd' > photos/august/notes.txt
---

Both can do most jobs. The difference is what's easy, what's safe, and what somebody can still read in a year.
Bash is made for **starting programs and moving files**. Python and similar languages are made for **working with
data**.

## Bash is a good choice when

- the work consists of commands you'd also type: copy, pack, search, start, check whether it worked;
- programs have to be connected with pipes;
- the script has to run where nothing else is installed: in an installer, or on a server you only visit once;
- it's short. Up to about 100 lines, a Bash script is usually the simplest thing that works.

## Another language is a better choice when

- there are **structures**: lists of records, tables in tables, a JSON document you change and write again;
- you think in **objects** with their own functions. Bash has only text, lists and [tables of names and values](/syntax/associative-arrays/);
- you **calculate** with decimals. Bash only knows whole numbers;
- you need **text beyond simple patterns**: CSV with quoted fields, HTML, dates in many formats;
- **errors must be handled one by one**: try something else, take back what was done;
- it needs **tests, several files or several authors**;
- it has to run on Windows as well.

One of these is enough to think about it. With two of them, changing now is cheaper than later.

First make sure that the other language is there: `python3 --version`. Most Linux servers have Python. Small
containers, Windows and new Macs often don't.

## The same task in both

Count the photos in each folder. In Bash:

```run
for folder in photos/*/; do
  count=$(find "$folder" -type f -iname '*.jpg' | wc -l)
  printf '%s %d\n' "$(basename "$folder")" "$count"
done
```

```output
august 1
july 2
```

In Python (it isn't on this machine):

```python
from pathlib import Path

for folder in sorted(Path("photos").iterdir()):
    if folder.is_dir():
        count = sum(f.is_file() and f.suffix.lower() == ".jpg" for f in folder.rglob("*"))
        print(folder.name, count)
```

About the same length, and Bash is quicker to write if you know the commands. Now a small extension: print the
folders ordered by count, with the total size in MB, and write the result as JSON for a web page. In Python
that's a dictionary, a call of `sorted` and one of `json.dumps`. In Bash you'd collect the numbers in an array,
pass text through `sort`, calculate with `awk` and build the JSON with `jq`: three languages in one file.

## Use both

You don't have to choose only one. A script can call the other language where that one is stronger.

**Bash around, Python inside.** The script prepares files and starts things; a small Python program does the
part with the data:

```sh
#!/usr/bin/env bash
set -euo pipefail
curl -fsS https://shop.example/export.csv -o orders.csv
python3 summarise.py orders.csv > report.json
rsync -a report.json web01:/srv/site/
```

**Python around, commands inside.** Pass the arguments as a list and no shell reads them, so names with spaces
do no harm:

```python
import subprocess
subprocess.run(["rsync", "-a", "report.json", "web01:/srv/site/"], check=True)
```

`check=True` stops the program when the command fails, like `set -e` in Bash. Without it, Python goes on.

## When a script has grown too large

- Don't rewrite everything at once. Take out the part with the data first, and let the old script call the
  new program.
- Write down what the old one does with odd input before you change it: [tests](/guides/test-your-scripts/) for
  the old script are also tests for the new one.
- Keep the same options and exit statuses. Cron jobs and other scripts depend on them.

## What about sh, awk or Go?

- **`sh`** instead of Bash makes sense where Bash is missing: Alpine containers, routers. You lose arrays and
  `[[ ]]`. See [Bash, sh and zsh](/guides/bash-sh-zsh/).
- **`awk`** is a complete language for text in columns, and is installed almost everywhere. See
  [which text tool](/guides/which-text-tool/).
- **Go or Rust** turn a program into one file that runs without anything else installed. That's useful for a tool
  that you hand to many people.
