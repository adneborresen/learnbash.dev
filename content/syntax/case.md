---
title: "Case: `case … in … esac`"
description: Compares one value with several patterns and runs the commands of the first that matches.
category: Tests and decisions
keywords: [switch, switch case, case statement, select by value, menu, many if elif, esac]
related: [syntax/if, syntax/compare-strings, syntax/glob, syntax/getopts, syntax/select]
exercises: [choose-a-path, options-like-the-pros, args-parser, tidy-downloads]
setup: |
  cat > server.sh <<'EOF'
  #!/bin/bash
  case $1 in
    start)
      echo "starting"
      ;;
    stop | quit)
      echo "stopping"
      ;;
    *)
      echo "Usage: $0 start|stop" >&2
      exit 2
      ;;
  esac
  EOF
---

## One value, several possibilities

This script decides by its first argument what to do:

```run
cat server.sh
```

```output
#!/bin/bash
case $1 in
  start)
    echo "starting"
    ;;
  stop | quit)
    echo "stopping"
    ;;
  *)
    echo "Usage: $0 start|stop" >&2
    exit 2
    ;;
esac
```

```run
bash server.sh start
bash server.sh quit
bash server.sh restart; echo "exit status: $?"
```

```output
starting
stopping
Usage: server.sh start|stop
exit status: 2
```

- The value after `case` needs no quotes, even if it contains spaces.
- Each pattern ends with `)`, each group of commands with `;;`.
- `|` separates patterns that share the same commands.
- `*` matches everything. Put it last, for all that wasn't expected.
- `esac` is `case` backwards, and ends it.

Only the first pattern that matches counts. If none does, nothing happens.

## Patterns

The patterns are the [wildcards](/syntax/glob/) you know from file names. `*` stands for any text, `?` for
one character, `[…]` for one from a set:

```run
for file in photo.JPG notes.txt backup.tar.gz README; do
  case $file in
    *.jpg | *.JPG) echo "$file: picture" ;;
    *.tar.*)       echo "$file: archive" ;;
    *.*)           echo "$file: something else" ;;
    *)             echo "$file: no extension" ;;
  esac
done
```

```output
photo.JPG: picture
notes.txt: something else
backup.tar.gz: archive
README: no extension
```

The order matters: `*.*` would match all of the first three. Short branches fit on one line, as here.

## Yes or no

```run
answer=Yes
case ${answer,,} in
  y | yes) echo "deleting" ;;
  *)       echo "nothing deleted" ;;
esac
```

```output
deleting
```

`${answer,,}` turns the answer into lower case, so that `YES` and `Yes` are accepted too.

## Go on after a match

`;;&` instead of `;;` also tries the patterns that follow. `;&` runs the next group without looking at its
pattern. Both are rare, and need Bash 4 or later:

```run
code=503
case $code in
  5??) echo "the server's fault" ;;&
  503) echo "try again later" ;;
esac
```

```output
the server's fault
try again later
```

## Usual mistakes

- **Quotes around a pattern.** `"*.txt")` only matches a value that is exactly `*.txt`. Quote the parts that
  are plain text and contain spaces: `"May report"*)`.
- **`syntax error near unexpected token ')'`**: usually the `;;` before that line is missing.
- **`[0-9]*)` for "a number"** matches everything that *starts* with a digit, such as `7 lamps`. For a real
  check, use a [regular expression](/syntax/regex-match/).
- **`*)` at the top** catches everything, and the patterns below it never run.
- **No `*)` at all.** A typing mistake then passes in silence. Say what was expected instead.
