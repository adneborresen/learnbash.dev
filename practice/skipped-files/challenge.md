---
id: skipped-files
title: It skips some files
kind: fix
level: Medium
topics: [loops, robust scripts]
check: state
edit: [archive-invoices.sh]
---

## Task

Every evening, `~/archive-invoices.sh` moves the invoices from `~/inbox` to `~/archive`. The
accountant writes:

> I'm missing four invoices: one from Berg & Sons, two from Oda Ceramics, and the phone bill. They're
> still in the inbox, and have been for days! The script never complains. Tonight it will say
> `Archived: 3` again, as if that were all.

Repair the script. In the end, `./archive-invoices.sh`

- moves every `.pdf` file that lies directly in `~/inbox` to `~/archive`, under the same name,
  whatever that name is: spaces anywhere, quotes, `*`, a dash at the start,
- leaves other files and all folders in the inbox as they are, even a folder called `scans.pdf`,
- prints how many invoices it has moved, as its last line: `Archived: 12`, or `Archived: 0` when there
  was nothing to do.

You don't have to run it before you press **Check**: the check tries it in a copy of your home folder,
with other files.

## Hint 1

What do the skipped names have in common? Put `echo "[$file]"` into the loop, as its first line, to see
what the script takes for a file name.

## Hint 2

A loop doesn't need `ls`. The shell can list the names itself, each in one piece: `for file in ./*.pdf`.
Keep the test whether it is a file: for folders, and for the evening when there is no invoice at all.
Keep the quotes around `"$file"`, too.

## Explanation

With `echo "[$file]"` in the loop, `Berg & Sons.pdf` shows up as

```
[Berg]
[&]
[Sons.pdf]
```

`$(ls)` without quotes is one long text that the shell splits at every space. None of these pieces is
a file, so `[ -f "$file" ] || continue` skips them, silently. That test was meant for folders. It also
hid the mistake.

```sh
for file in ./*.pdf; do
  [ -f "$file" ] || continue
  mv "$file" ~/archive/ && count=$((count + 1))
done
```

The shell replaces `./*.pdf` with the matching names, and each stays one word, whatever is in it. If
nothing matches, the pattern itself is left over: then `$file` is `./*.pdf`, and the test skips it.
(`shopt -s nullglob` makes such a pattern disappear, but a folder called `scans.pdf` still needs the
test.) The `./` protects names that start with a dash, such as `-v.pdf`, which `mv` would take for an
option.

Usual mistakes:

- **`for file in "$(ls)"`** gives one single round, with all names in one text.
- **`mv $file`** without quotes splits the name again, one step later.
- **`ls | while read file`** loses spaces at the start of a name and trips over backslashes. And the
  loop after a pipe runs in a shell of its own, so `count` is still 0 at the end. If you need `find`, for example to search subfolders, let it separate the names
  with a character that can't be in them:

  ```sh
  while IFS= read -r -d '' file; do
    …
  done < <(find ~/inbox -maxdepth 1 -type f -name '*.pdf' -print0)
  ```

- **Moving the four files by hand.** The next ones with spaces are stuck again tomorrow.
