---
id: tidy-downloads
title: Tidy the downloads
kind: script
level: Medium
topics: [files, loops, conditions]
check: state
edit: [tidy.sh]
---

## Task

Everything lands in the downloads folder, and nothing ever leaves it. Write `~/tidy.sh`, so that
`./tidy.sh FOLDER` sorts the files into subfolders **of that folder**, by the ending of their names:

| Ending | Goes to |
|---|---|
| `.jpg`, `.jpeg`, `.png`, `.gif` | `pictures` |
| `.pdf`, `.txt`, `.docx` | `documents` |
| `.zip`, `.gz` | `archives` |

- Capital letters make no difference: `IMG_2041.JPG` is a picture. Names can contain spaces, or
  begin with a `-`.
- The script makes the subfolders it needs. It makes no others.
- All other files stay where they are. So do hidden files, and folders, even if one is called
  `holiday.zip`.
- **Nothing is overwritten.** If there is already a file of that name in the subfolder, the new one
  stays where it is, and the script says so on the error output: `Already there: map.pdf`
- It has to be possible to run it again, now or in a month: it sorts what is new and leaves the rest
  alone.
- If FOLDER isn't a folder, there is a message on the error output, and exit status 1.

The script needs no other output. `~/downloads` is a folder to try it on.

## Hint 1

Go through the files one by one. For each there are three questions, in this order: is it something
to sort at all? Where does it belong? Is the place free? For the second, one word is compared with
several patterns.

## Hint 2

`cd "$1" || exit 1` first makes everything shorter. In the loop, `[ -f "$file" ] || continue` skips
folders. `case "${file,,}" in *.jpg | *.jpeg | …) target=pictures ;; … *) continue ;; esac` finds
the subfolder. `mkdir -p` doesn't mind if it is there already, and `[ -e "$target/$file" ]` tells
you whether the name is taken.

## Explanation

```sh
for file in *; do
  [ -f "$file" ] || continue
  case "${file,,}" in
    *.jpg | *.jpeg | *.png | *.gif) target=pictures ;;
    *.pdf | *.txt | *.docx) target=documents ;;
    *.zip | *.gz) target=archives ;;
    *) continue ;;
  esac
  mkdir -p "$target"
  if [ -e "$target/$file" ]; then
    echo "Already there: $file" >&2
  else
    mv -- "$file" "$target/"
  fi
done
```

`case` with patterns does what would otherwise take a dozen comparisons. The word it looks at is
`${file,,}`, the name in small letters. `$file` itself keeps its capitals, because the file must
still be found and keep its name.

`continue` goes on with the next file. For everything that doesn't belong anywhere, that is the
whole job. The `--` tells `mv` that no options follow, so that a file called `-list.txt` isn't taken
for one.

What makes the script safe to run twice?

- `mkdir -p` is content if the folder exists. Plain `mkdir` would report an error.
- `[ -f "$file" ]` skips the subfolders from the first run, and an empty folder too: there, `*`
  finds nothing and stays as it is, and a file called `*` doesn't exist.
- `[ -e "$target/$file" ]` protects what is there. Without it, a second `map.pdf` would silently
  replace the first, and `mv` never asks in a script.

`mv -n` also refuses to overwrite, and is a good second line of defence. But depending on its
version, it doesn't say anything and may even report success, so you would never hear of the file
that is left.

One `mv *.jpg *.png pictures/` looks shorter. It needs a line for each kind, misses `.JPG`,
complains if there isn't any `.png`, and overwrites. For a one-time job at the prompt it is fine;
for a script that runs every week it isn't.
