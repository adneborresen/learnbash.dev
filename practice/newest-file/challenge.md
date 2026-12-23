---
id: newest-file
title: The newest file
kind: drill
level: Easy
topics: [files]
check: answer
answer_label: Name of the file
expected_answer: delivery terms.txt
---

## Task

Forty files are in `~/shared`, and people have changed them in no particular order. Which one was
changed **last**?

Enter the complete name of that file, with its ending, for example `lunch-menu.txt`.

Don't trust the dates in the names. They say what a file is about, not when somebody saved it.

## Hint 1

A plain list of files is in alphabetical order. The program that lists files can also show when each
one was changed, and it can use those times for the order.

## Hint 2

`ls -t` puts the file that was changed last at the top. Add `-l` to see the dates as well.

## Explanation

```sh
ls -t ~/shared | head -n 1
```

`ls -t` sorts by the time of the last change, newest first. The first line is the answer, and
`head -n 1` hides the other 39.

Every file has such a time, and the system updates it whenever the contents change. The name is only
text: `price-list-2027.txt` was already finished in October.

Reading the dates of a plain `ls -l` goes wrong easily, for two reasons:

- `ls -l` shows minutes, not seconds. Two of these files were changed at 17:42 on the same day.
- For files that are more than about six months old, it shows the year instead of the time.
  `Nov 28  2025` looks newer than any file of 26 November if you only read the first part.

The usual slip is `ls -tr`. The `r` reverses the order, so the **oldest** file comes first. That is
useful without `head`: in `ls -ltr` the newest file is at the bottom, right above your prompt.

`ls` looks at one folder. To search the folders below it too, let `find` print the time in seconds
in front of each name, and sort those numbers:

```sh
find ~/shared -type f -printf '%T@ %p\n' | sort -n | tail -n 1
```

If a name has spaces, `ls` puts quotes around it in the terminal. They are not part of the name.
