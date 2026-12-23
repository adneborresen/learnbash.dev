---
title: dirname
description: Prints the folder part of a path, that is, the path without its last name.
category: Files and folders
keywords: [folder of a file, parent folder, path without file name, directory from path, script folder, parent directory]
usage: dirname [OPTION] NAME...
options:
  - flags: ["-z", "--zero"]
    text: End each path with a null character instead of a new line.
related: [commands/basename, commands/realpath, commands/cd, syntax/string-operations]
exercises: [parts-of-a-path]
setup: |
  mkdir -p tools
  printf 'mail=shop@example.com\n' > tools/settings.conf
  cat > tools/report.sh <<'EOF'
  #!/bin/bash
  dir=$(dirname "$0")
  echo "The script is in: $dir"
  cat "$dir/settings.conf"
  EOF
  chmod +x tools/report.sh
---

## Get the folder from a path

```run
dirname /var/log/shop/app.log
dirname /var/log/shop
```

```output
/var/log/shop
/var/log
```

`dirname` cuts off the last part, whatever it is. It works on the text only: the path doesn't have to exist,
and it doesn't know whether the last part is a file or a folder.

A name without a slash is in the current folder, so the answer is a dot:

```run
dirname app.log
```

```output
.
```

## Find files next to a script

A script often needs a file from its own folder. The name alone would be looked up in the folder where the
script was *started*. `$0` is the path the script was started with, and `dirname` turns it into a folder:

```run
cat tools/report.sh
tools/report.sh
```

```output
#!/bin/bash
dir=$(dirname "$0")
echo "The script is in: $dir"
cat "$dir/settings.conf"
The script is in: tools
mail=shop@example.com
```

The result is relative, so it's wrong after the script changes folder with `cd`. This gives an absolute path:

```sh
dir=$(cd -- "$(dirname -- "$0")" && pwd)
```

## Create the folder for a file

```run
file=reports/2025/june.txt
mkdir -p "$(dirname "$file")"
echo "total 120" > "$file"
cat reports/2025/june.txt
```

```output
total 120
```

## Without starting a program

Bash can remove the last part itself. It only works when there is a slash in the path:

```run
path=/var/log/shop/app.log
echo "${path%/*}"
```

```output
/var/log/shop
```

For `app.log`, `${path%/*}` gives `app.log` and not a dot.

## Usual mistakes

- **Missing quotes.** In `$(dirname $file)`, a path with spaces becomes several arguments and several lines of
  output. Write `"$(dirname "$file")"`. The inner quotes don't end the outer ones.
- **A script reached through a link.** `$0` is then the path of the link, so `dirname` gives the link's
  folder. `dirname "$(realpath "$0")"` gives the folder of the script itself.
