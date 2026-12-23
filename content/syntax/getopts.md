---
title: "Script options: `getopts`"
description: Give a script options such as -v and -o FILE, with a usage message, defaults and checks.
category: Script options
keywords: [parse arguments, command line options, script flags, usage message, long options, "--help", argument parsing, required option]
related: [commands/getopts, guides/command-line-options, syntax/case, syntax/positional-parameters, commands/shift]
exercises: [options-like-the-pros, how-do-i-use-this]
setup: |
  cat > resize.sh <<'EOF'
  #!/bin/bash
  usage() {
    echo "Usage: $0 [-v] [-w WIDTH] FILE..."
    echo "  -v        say what is done"
    echo "  -w WIDTH  the new width in pixels (default 800)"
    echo "  -h        show this help"
  }

  verbose=no
  width=800
  while getopts 'vw:h' option; do
    case $option in
      v) verbose=yes ;;
      w) width=$OPTARG ;;
      h) usage; exit 0 ;;
      *) usage >&2; exit 2 ;;
    esac
  done
  shift $(( OPTIND - 1 ))

  if (( $# == 0 )); then
    usage >&2
    exit 2
  fi

  for file in "$@"; do
    [[ $verbose == yes ]] && echo "working on $file"
    echo "$file: $width pixels wide"
  done
  EOF
  cat > deploy.sh <<'EOF'
  #!/bin/bash
  dry_run=no
  server=web01
  while (( $# > 0 )); do
    case $1 in
      -n | --dry-run) dry_run=yes; shift ;;
      -s | --server)  server=${2:?needs a name}; shift 2 ;;
      --server=*)     server=${1#*=}; shift ;;
      --)             shift; break ;;
      -*)             echo "unknown option: $1" >&2; exit 2 ;;
      *)              break ;;
    esac
  done
  echo "server: $server, dry run: $dry_run, version: $1"
  EOF
  chmod +x resize.sh deploy.sh
---

## A complete script to copy

```run
cat resize.sh
```

```output
#!/bin/bash
usage() {
  echo "Usage: $0 [-v] [-w WIDTH] FILE..."
  echo "  -v        say what is done"
  echo "  -w WIDTH  the new width in pixels (default 800)"
  echo "  -h        show this help"
}

verbose=no
width=800
while getopts 'vw:h' option; do
  case $option in
    v) verbose=yes ;;
    w) width=$OPTARG ;;
    h) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done
shift $(( OPTIND - 1 ))

if (( $# == 0 )); then
  usage >&2
  exit 2
fi

for file in "$@"; do
  [[ $verbose == yes ]] && echo "working on $file"
  echo "$file: $width pixels wide"
done
```

```run
./resize.sh lamp.jpg "new desk.jpg"
./resize.sh -v -w 400 lamp.jpg
./resize.sh -x lamp.jpg; echo "exit status: $?"
```

```output
lamp.jpg: 800 pixels wide
new desk.jpg: 800 pixels wide
working on lamp.jpg
lamp.jpg: 400 pixels wide
./resize.sh: illegal option -- x
Usage: ./resize.sh [-v] [-w WIDTH] FILE...
  -v        say what is done
  -w WIDTH  the new width in pixels (default 800)
  -h        show this help
exit status: 2
```

## The parts

1. **`usage`** is a function, because it's needed in three places. Asked for with `-h`, it's a normal result. After
   a mistake, it goes to the error output, and the exit status is 2, which is customary for a wrong call.
2. **Defaults first.** Every option has a variable with a value before the loop starts.
3. **`'vw:h'`** lists the letters. The colon after `w` says that `-w` takes a value, which arrives in `OPTARG`.
4. **`*)`** catches wrong options. `getopts` has already printed what was wrong.
5. **`shift $(( OPTIND - 1 ))`** removes the options. Afterwards, `$1`, `$#` and `"$@"` are only about the rest.

`getopts` understands `-vw 400` and `-w400` too, and stops at `--`. The page of the
[`getopts`](/commands/getopts/) command has the details, and shows how to write your own error messages.

## Check the values

`getopts` only checks that there is a value, not whether it makes sense. Do that after the loop:

```sh
if [[ ! $width =~ ^[0-9]+$ ]]; then
  echo "$0: the width must be a number, not '$width'" >&2
  exit 2
fi
```

An option that must be given has an empty default, and is checked at the same place:
`[[ -n $server ]] || { usage >&2; exit 2; }`.

## Long options such as `--dry-run`

`getopts` only knows single letters. For words, go through the arguments yourself:

```run
cat deploy.sh
```

```output
#!/bin/bash
dry_run=no
server=web01
while (( $# > 0 )); do
  case $1 in
    -n | --dry-run) dry_run=yes; shift ;;
    -s | --server)  server=${2:?needs a name}; shift 2 ;;
    --server=*)     server=${1#*=}; shift ;;
    --)             shift; break ;;
    -*)             echo "unknown option: $1" >&2; exit 2 ;;
    *)              break ;;
  esac
done
echo "server: $server, dry run: $dry_run, version: $1"
```

```run
./deploy.sh --dry-run --server web02 1.4
./deploy.sh --server=db01 1.4
./deploy.sh --serv web02 1.4
```

```output
server: web02, dry run: yes, version: 1.4
server: db01, dry run: no, version: 1.4
unknown option: --serv
```

Each branch removes what it has used, with `shift` or `shift 2`. This version doesn't take joined letters such as
`-ns`.

## Usual mistakes

- **No `shift` after the loop.** `$1` is then still `-v`.
- **The colon in front of the letter.** `w:` means that `-w` takes a value. In `:w`, it doesn't: a colon at the very
  start is something else, and switches off the messages of `getopts`.
- **Options after the file names** aren't seen: `./resize.sh lamp.jpg -v` treats `-v` as a file. Most people know
  that options come first, but say so in the usage line.
- **Without any options at all**, positions are enough: `$1`, `$2`. More than two or three are hard to remember,
  and then options are better.
