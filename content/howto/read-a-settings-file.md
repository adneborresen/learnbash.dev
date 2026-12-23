---
title: How do I read settings from a file?
description: Keep the settings of a script in a file of their own, with defaults, and read it with source, or line by line when you don't trust it.
category: Inside a script
keywords: [config file, configuration, read variables from file, load .env, source config, key=value file, ini file, settings, parse config]
related: [commands/source, howto/folder-of-the-script, syntax/default-values, howto/change-a-setting-in-a-file, howto/keep-passwords-out-of-scripts]
exercises: [prove-it, split-the-record]
setup: |
  cat > backup.conf <<'EOS'
  # What to back up, and where to
  target="/srv/backup/web shop"
  keep=14
  EOS
---

```sh
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

keep=7                          # the default
if [[ -r $here/backup.conf ]]; then
  source "$here/backup.conf"
fi
```

The settings are lines such as `keep=14`, written like in a script. `source` runs them, and afterwards the
variables are there. What's set before `source` is the default for everything that the file doesn't mention. The
first line finds the [folder of the script](/howto/folder-of-the-script/), so that it doesn't matter where it's
started from.

```run
cat > backup.sh <<'END'
#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
keep=7
compress=yes
if [[ -r $here/backup.conf ]]; then
  source "$here/backup.conf"
fi
: "${target:?is missing in backup.conf}"
echo "to $target, keep $keep days, compress: $compress"
END
cat backup.conf
bash backup.sh
```

```output
# What to back up, and where to
target="/srv/backup/web shop"
keep=14
to /srv/backup/web shop, keep 14 days, compress: yes
```

The line with `:?` stops the script with `target: is missing in backup.conf` if nobody has set it. That's for
settings without a sensible default.

## If you don't trust the file

`source` runs whatever is in the file, commands too. That's fine for your own file. If other people or programs
write it, read it line by line and accept only the names you know:

```run
cat > read-conf.sh <<'END'
#!/bin/bash
set -euo pipefail
target='' keep=7
while IFS= read -r line || [[ -n $line ]]; do
  if [[ -z $line || $line == '#'* ]]; then continue; fi
  name=${line%%=*}
  value=${line#*=}
  case $name in
    target) target=$value ;;
    keep)   keep=$value ;;
    *) echo "unknown setting: $name" >&2; exit 1 ;;
  esac
done < "$1"
echo "to $target, keep $keep days"
END
cat > simple.conf <<'END'
# no quotes needed here
target=/srv/backup/web shop
keep=$(rm -rf photos)
END
bash read-conf.sh simple.conf
```

```output
to /srv/backup/web shop, keep $(rm -rf photos) days
```

The command in the file is only text now. Before you calculate with `keep`, check that
[it's a number](/howto/is-it-a-number/). In this kind of file, quotes, and comments behind a value, would become
part of the value.

## Pass the settings on to other programs

The variables belong to the script alone. Programs that it starts, for example those that expect a `.env` file,
see them only if they're exported. `set -a` does this for everything that follows, `set +a` ends it:

```sh
set -a
source ./.env
set +a
```

## Usual mistakes

- **JSON read with `source`** can't work. Use [`jq`](/commands/jq/): `keep=$(jq -r .keep settings.json)`.
- **Spaces around `=`.** `keep = 14` is the command `keep`, and gives `keep: command not found`.
- **Missing quotes.** `target=web shop` tries to run the command `shop`. Values with spaces need quotes when the
  file is read with `source`.
- **`source backup.conf`** without a slash first looks in the folders of `PATH`. Write `source ./backup.conf` or
  a full path.
- **`IFS='=' read -r name value`** looks shorter, but it loses a single `=` at the end of a value, as in
  `key=c2hvcHM=`. Keys often end like that.
- **`$'\r': command not found`**: the file was saved on Windows.
  [Convert the line endings](/howto/windows-line-endings/).
