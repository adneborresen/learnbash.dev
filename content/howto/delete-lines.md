---
title: How do I delete lines from a file?
description: Remove the lines that contain a word, or lines by number, with sed, keep a copy, and see first which lines would go.
category: Files and folders
keywords: [remove lines containing, delete line from file, remove line by number, sed delete line, delete first line, remove empty lines, remove matching lines, remove last line, remove blank lines, delete empty lines]
related: [commands/sed, commands/grep, howto/remove-duplicate-lines, howto/show-line-number-n]
exercises: [only-some-lines, edit-the-file-itself, no-blank-lines, drop-the-noise]
setup: |
  cat > shop.conf <<'EOF'
  # shop settings
  port = 8080
  debug = on

  mail = help@shop.example
  debug_log = /tmp/shop.log
  EOF
  printf 'ada@shop.example\nada@shop-example.org\nbo@shop.example\n' > newsletter.txt
---

```sh
grep -n 'debug' shop.conf
sed -i.bak '/debug/d' shop.conf
```

The first line shows which lines would go. The second deletes them: `/debug/` chooses every line that contains
`debug`, `d` deletes it, and `-i.bak` changes the file and keeps the original as `shop.conf.bak`.

```run
grep -n 'debug' shop.conf
```

```output
3:debug = on
6:debug_log = /tmp/shop.log
```

That is one line too many: the second is another setting. `^` stands for the beginning of the line, and with the
space after the word only the right one is left:

```run
grep -n '^debug ' shop.conf
sed -i.bak '/^debug /d' shop.conf
cat shop.conf
```

```output
3:debug = on
# shop settings
port = 8080

mail = help@shop.example
debug_log = /tmp/shop.log
```

## By number

| Command | Deletes |
|---|---|
| `sed -i.bak '1d' FILE` | the first line |
| `sed -i.bak '3d' FILE` | line 3 |
| `sed -i.bak '3,5d' FILE` | lines 3 to 5 |
| `sed -i.bak '3d;8d' FILE` | lines 3 and 8 |
| `sed -i.bak '$d' FILE` | the last line |

Leave out `-i.bak` to see the result first.

## Empty lines

```run
sed '/^[[:space:]]*$/d' shop.conf
```

```output
# shop settings
port = 8080
mail = help@shop.example
debug_log = /tmp/shop.log
```

The pattern also matches lines that contain only spaces.

## Exactly this line, whatever is in it

In a pattern, a dot, a star or a slash means something else. `grep -vxF` compares whole lines (`-x`) with the text as
it is (`-F`) and prints all others (`-v`). This is the safe way when the line comes from a variable:

```run
gone=ada@shop.example
grep -vxF -- "$gone" newsletter.txt > newsletter.new
cat newsletter.new
```

```output
ada@shop-example.org
bo@shop.example
```

If that's right, replace the file: `mv newsletter.new newsletter.txt`.

## Usual mistakes

- **`grep -v debug shop.conf > shop.conf`** leaves an empty file. The shell empties it before `grep` reads it.
- **Two commands for two numbers.** After `sed -i '3d'`, the old line 8 is line 7. Delete both at once, as in the
  table.
- **``unknown command: `o'``** after `sed '/srv/old/d'`: the slash in the path ends the pattern. Choose another
  separator, with a backslash in front of the first one: `sed '\|/srv/old|d'`.
- **`sed '/debug/d' shop.conf` changes nothing in the file.** Without `-i`, `sed` only prints the result.
- **Running it twice** with `-i.bak`: the second run replaces the copy by the file that was already changed.
