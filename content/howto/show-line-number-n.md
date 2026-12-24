---
title: How do I show only line 5 of a file?
description: Print one line or a range of lines by their numbers with sed, and look at the place an error message names.
category: Files and folders
keywords: [print specific line, nth line of a file, get line by number, print lines 10 to 20, line range, go to line, sed -n p, replace nth line, replace a line by number, line number]
related: [commands/sed, commands/head, commands/nl, howto/delete-lines, commands/tail]
exercises: [middle-of-the-file, only-some-lines]
setup: |
  cat > orders.csv <<'EOF'
  order;customer;item
  1001;Olsen;desk lamp
  1002;Baker;bookend
  1003;Ito;shelf
  1004;Novak;pen tray
  1005;Reyes;chair
  EOF
  cat > check.sh <<'EOF'
  #!/bin/bash
  # Are there orders?

  if [ -f orders.csv ]; then
    echo "$(wc -l < orders.csv) lines"
    ecoh "Ready to send."
  fi
  EOF
---

```run
sed -n '5p' orders.csv
```

```output
1004;Novak;pen tray
```

`5p` means "print line 5". Without `-n`, `sed` would print all the other lines as well. In a very large file,
`sed -n '5{p;q}'` stops reading after that line.

## From line 2 to line 4

```run
sed -n '2,4p' orders.csv
```

```output
1001;Olsen;desk lamp
1002;Baker;bookend
1003;Ito;shelf
```

`sed -n '4,$p'` prints everything from line 4 on. For the beginning and the end of a file there are shorter ways:
`head -n 3` prints the first three lines, `tail -n 3` the last three.

## The number is in a variable

Use double quotes, so that Bash puts in the number. `$( )` stores the line in another variable:

```run
n=3
line=$(sed -n "${n}p" orders.csv)
echo "Line $n is: $line"
```

```output
Line 3 is: 1002;Baker;bookend
```

If the file has fewer lines, `sed` prints nothing, and `$line` is empty.

## Replace this line

`3c` changes line 3 into the text after it. Look at the result first, then let `-i` write it into the file:

```run
sed '3c 1002;Baker;two bookends' orders.csv | head -n 4
```

```output
order;customer;item
1001;Olsen;desk lamp
1002;Baker;two bookends
1003;Ito;shelf
```

With a variable: `sed "${n}c $text" orders.csv`. A backslash in the text has a special meaning for `sed`. How to [delete a line](/howto/delete-lines/)
or [add one](/howto/insert-a-line-after-another/) has pages of its own.

## An error message names a line

Here it's line 6:

```run
bash check.sh
```

```output
6 lines
check.sh: line 6: ecoh: command not found
```

`nl -ba` puts the number in front of each line, also of the empty ones. So you see the place with what is around it:

```run
nl -ba check.sh | sed -n '5,7p'
```

```output
     5	  echo "$(wc -l < orders.csv) lines"
     6	  ecoh "Ready to send."
     7	fi
```

To go there in an editor, put the number after a plus: `nano +6 check.sh`. `vim` and `less` understand that too.

## Usual mistakes

- **`head -n 5 orders.csv | tail -n 1`** also prints line 5, but if the file has only three lines, it prints the
  third and says nothing.
- **`sed -n '5p'` in a loop over all lines** reads the whole file again for every line. Use
  [`while read`](/syntax/read-lines/) for that.
- **The first line of a table is the header.** The fifth order is on line 6.
- **`sed -n "$p"`** in double quotes: Bash takes `$p` for a variable. Keep single quotes when there's no variable.
