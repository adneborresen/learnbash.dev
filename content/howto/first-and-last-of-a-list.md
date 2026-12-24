---
title: How do I get the first or last element of a list?
description: Read the first, the last or the last few elements of a Bash array, or everything except them.
category: Text and variables
keywords: [last element of array, first element, array index -1, last argument, remove last element, pop, shift array, all but the first, slice array, newest file in list]
related: [syntax/arrays, howto/loop-over-a-list, howto/sort-a-list, syntax/positional-parameters, howto/newest-file]
exercises: [a-list, grow-the-list]
setup: |
  touch backup-2026-05-0{1..4}.tar
---

```sh
first=${items[0]}
last=${items[-1]}
```

Counting starts at 0, and a negative number counts from the end. A wildcard gives names in alphabetical order. So when
the date is in the name, the last file is the newest:

```run
backups=(backup-*.tar)
echo "oldest: ${backups[0]}"
echo "newest: ${backups[-1]}"
```

```output
oldest: backup-2026-05-01.tar
newest: backup-2026-05-04.tar
```

The old Bash on a Mac doesn't know negative numbers here. There, the last element is
`${items[${#items[@]}-1]}`.

## The first or last few

After `[@]` come the position to start from and how many to take. A negative start needs a space before the minus:

```run
printf '%s\n' "${backups[@]:0:2}"
echo "---"
printf '%s\n' "${backups[@]: -2}"
```

```output
backup-2026-05-01.tar
backup-2026-05-02.tar
---
backup-2026-05-03.tar
backup-2026-05-04.tar
```

## Everything except the first or the last

```run
echo "${backups[@]:1}"
echo "${backups[@]:0:${#backups[@]}-1}"
```

```output
backup-2026-05-02.tar backup-2026-05-03.tar backup-2026-05-04.tar
backup-2026-05-01.tar backup-2026-05-02.tar backup-2026-05-03.tar
```

`${#backups[@]}` is the number of elements, so the second line takes one less than all.

## Remove it from the list

```run
queue=(anna ben carla)
queue=("${queue[@]:1}")
unset 'queue[-1]'
echo "${queue[@]}"
```

```output
ben
```

The second line takes away the first element, `unset` the last one. The quotes around `queue[-1]` keep Bash from taking
the brackets for a wildcard.

## The last argument, the last word

```run
set -- lamp desk rug
echo "${@: -1}"
text="Harbour Street 12"
echo "${text##* }"
```

```output
rug
12
```

`set --` only gives the shell some arguments to show it. In a script, they come from the call. For the last line of a
file, use `tail -n 1`.

## Usual mistakes

- **An empty list.** `${items[-1]}` then gives `bad array subscript`. Check `(( ${#items[@]} ))` first.
- **More than there are.** `"${items[@]: -5}"` from a list of three gives nothing at all, not the three.
- **`${items: -1}`** without `[@]` is the last *character* of the first element.
- **`$items[0]`** without braces is the first element followed by the text `[0]`.
- **Zsh**, the shell in a Mac's terminal, counts from 1. A line that works in a Bash script gives another element there,
  or none.
