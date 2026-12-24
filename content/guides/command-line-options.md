---
title: Give your script arguments and options
description: "Read arguments, check them, and add options such as -v, -o FILE or --dry-run to a Bash script, with getopts or with a small loop."
category: Write better scripts
keywords: [parse command line arguments, getopts tutorial, long options, flags, script parameters, optarg, default values, usage message, argument parsing, argparse]
related: [syntax/positional-parameters, syntax/getopts, syntax/case, guides/script-template, commands/shift]
exercises: [greet-by-name, every-argument, how-do-i-use-this, options-like-the-pros, args-parser]
setup: |
  mkdir -p site
  printf 'hello\n' > site/index.html
---

A script becomes useful for more than one case when you can tell it what to do: `./backup.sh site`,
`./backup.sh -v -o copy.tar.gz site`. This guide builds such a script in four steps.

## Arguments

The words after the script's name are its arguments. The script finds them as `$1`, `$2` and so on.

```run
cat > backup.sh <<'END'
#!/usr/bin/env bash
folder=$1
target=$2
echo "packing $folder into $target"
END
bash backup.sh site site.tar.gz
```

```output
packing site into site.tar.gz
```

| Written | Is |
|---|---|
| `$1` … `$9`, `${10}` | One argument |
| `$#` | How many there are |
| `"$@"` | All of them, each one whole |
| `$0` | The script's name as it was called |

The person who calls the script must quote a name with spaces:
`./backup.sh "summer photos" photos.tar.gz`. Inside the script, you must quote `"$1"`. [Positional
parameters](/syntax/positional-parameters/) has the details.

## Check them, and give defaults

If something is missing, say what was expected, and stop with status 2, the custom for wrong usage.
If something can be guessed, use a default:

```run
cat > backup.sh <<'END'
#!/usr/bin/env bash
if (( $# < 1 || $# > 2 )); then
  echo "Usage: ${0##*/} FOLDER [TARGET]" >&2
  exit 2
fi
folder=$1
target=${2:-$folder.tar.gz}
if [[ ! -d $folder ]]; then
  echo "${0##*/}: no such folder: $folder" >&2
  exit 1
fi
echo "packing $folder into $target"
END
bash backup.sh
bash backup.sh sitee
bash backup.sh site
```

```output
Usage: backup.sh FOLDER [TARGET]
backup.sh: no such folder: sitee
packing site into site.tar.gz
```

`${2:-…}` is `$2`, or the text after `:-` if there's no second argument.

## Short options with getopts

Two arguments are easy to remember, five aren't. Options have names, may come in any order, and can
be left out. Bash has [`getopts`](/syntax/getopts/) for reading them:

```run
cat > backup.sh <<'END'
#!/usr/bin/env bash
usage() { echo "Usage: ${0##*/} [-v] [-o TARGET] FOLDER"; }

verbose=
target=
while getopts 'vo:h' option; do
  case $option in
    v) verbose=yes ;;
    o) target=$OPTARG ;;
    h) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done
shift $(( OPTIND - 1 ))

if (( $# != 1 )); then usage >&2; exit 2; fi
folder=$1
target=${target:-$folder.tar.gz}
if [[ $verbose ]]; then echo "packing $folder into $target"; fi
tar -czf "$target" "$folder"
END
bash backup.sh -v -o copy.tar.gz site
bash backup.sh -vo again.tar.gz site
```

```output
packing site into copy.tar.gz
packing site into again.tar.gz
```

- `'vo:h'` lists the letters. A colon after a letter means that it takes a value.
- Each round of the loop puts one letter into `option`, and its value into `OPTARG`.
- `OPTIND` counts how far `getopts` got. `shift $(( OPTIND - 1 ))` removes the options, so that `$1`
  is the folder again.

Joined options (`-vo again.tar.gz`), `--` and missing values are handled for you:

```run
bash backup.sh -o
bash backup.sh -z site
```

```output
backup.sh: option requires an argument -- o
Usage: backup.sh [-v] [-o TARGET] FOLDER
backup.sh: illegal option -- z
Usage: backup.sh [-v] [-o TARGET] FOLDER
```

`getopts` stops at the first word that isn't an option. In `backup.sh site -v`, the `-v` is an
ordinary argument. Many programs do it like this; say so in your usage message by putting the
options first.

## Long options with a loop

`getopts` doesn't know long names such as `--dry-run`. For those, go through the arguments yourself.
It's a `while` around a `case`, and `shift` drops what has been dealt with:

```run
cat > backup.sh <<'END'
#!/usr/bin/env bash
set -euo pipefail
usage() {
  echo "Usage: ${0##*/} [-n|--dry-run] [-o|--output FILE] FOLDER..."
}
die() { echo "${0##*/}: $*" >&2; exit 2; }

dry_run=
output=backup.tar.gz
folders=()
while (( $# > 0 )); do
  case $1 in
    -n | --dry-run) dry_run=yes; shift ;;
    -o | --output)
      (( $# > 1 )) || die "$1 needs a file name"
      output=$2; shift 2 ;;
    --output=*) output=${1#*=}; shift ;;
    -h | --help) usage; exit 0 ;;
    --) shift; folders+=("$@"); break ;;
    -*) die "unknown option: $1" ;;
    *) folders+=("$1"); shift ;;
  esac
done
(( ${#folders[@]} > 0 )) || { usage >&2; exit 2; }

if [[ $dry_run ]]; then
  echo "would pack ${folders[*]} into $output"
else
  tar -czf "$output" -- "${folders[@]}"
fi
END
bash backup.sh --dry-run --output=site.tar.gz site
bash backup.sh site -n -o site.tar.gz
```

```output
would pack site into site.tar.gz
would pack site into site.tar.gz
```

```run
bash backup.sh --fast site
bash backup.sh site --output
```

```output
backup.sh: unknown option: --fast
backup.sh: --output needs a file name
```

What this one does and `getopts` doesn't: long names, `--name=value`, and options after the
arguments. What it doesn't do: joined short options such as `-no FILE`.

`--` ends the options, so that a folder called `-old` can be packed too. `-*` after all known
options catches typing mistakes. Without that line, `--fast` would be taken for a folder.

## Which one?

| Your script | Use |
|---|---|
| One or two arguments that are always needed | `$1` and `$2` |
| A few switches for yourself | `getopts` |
| Other people use it, or it can do harm | The loop, with long names and `--dry-run` |

There's also a program called `getopt`, without the `s`. The version on Linux knows long options,
the one on macOS doesn't. Prefer the loop.

## Choose names people know

| Option | Usually means |
|---|---|
| `-h`, `--help` | Show the help and stop |
| `-v`, `--verbose` | Say more |
| `-q`, `--quiet` | Say less |
| `-n`, `--dry-run` | Only show what would happen |
| `-o`, `--output` | Write the result to this file |
| `-f`, `--force` | Don't ask |
| `-r`, `--recursive` | Folders too |

## Usual mistakes

- **A password as an option.** Everybody on the machine can see it with `ps`. Read it from a file
  that only you can read, or with `read -rs`.
- **`$*` or `$@` without quotes** when passing the arguments on. `"$@"` is the only one that keeps
  names with spaces whole.
- **A forgotten `shift`** in the loop: it then never ends. Ctrl+C stops it.
- **Options in a string:** `opts="-v -o my file"`. Collect them in an array: `opts+=(-o "my file")`.
