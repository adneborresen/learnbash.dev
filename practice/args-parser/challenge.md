---
id: args-parser
title: Options in any order
kind: script
level: Hard
topics: [robust scripts, loops, arrays]
check: state
edit: [join.sh]
---

## Task

Good commands understand their options wherever you put them. Write `~/join.sh`, which joins text
files: it writes the contents of all given files, in the given order, to its normal output or into a
file.

```sh
./join.sh intro.txt "part 1.txt" -v -o book.txt
```

| Option | Meaning |
|---|---|
| `-o FILE` | write into FILE instead of the normal output |
| `--output=FILE` | the same |
| `-v` | say `Adding NAME` on the error output for each file, in order |
| `--` | no more options: everything after it is a file, even `-v` |

- Options can stand before, between and after the files.
- Every other argument that begins with `-` is a mistake.
- Without `-v`, the script says nothing if all goes well.

If one of these things is wrong, the script writes a message to the error output that names the
problem, and ends with **exit status 2**, before it has written or changed anything else:

- an unknown option (the message contains it, for example `Unknown option: -x`)
- `-o` at the end, without a file name
- no files to join
- a file that can't be read (the message contains its name)

## Hint 1

Two phases: first look at all arguments and only write down what you find, then do the work. For the
first, a loop looks at the first argument, decides, and removes it, until none is left. Some options
need to remove two.

## Hint 2

`while (($# > 0)); do case $1 in … esac; shift; done` is the frame. The branches are `-o)`,
`--output=*)`, `-v)`, `--)`, `-*)` and `*)`, in this order. Collect the files with `files+=("$1")`.
`${1#*=}` is what comes after the first `=`. After `--`, add all of `"$@"` to the files and leave
the loop with `break`. Before the work begins, check `${#files[@]}` and every file.

## Explanation

```sh
while (($# > 0)); do
  case $1 in
    -o)
      (($# >= 2)) || die "-o needs a file name"
      output=$2
      shift
      ;;
    --output=*) output=${1#*=} ;;
    -v) verbose=yes ;;
    --)
      shift
      files+=("$@")
      break
      ;;
    -*) die "Unknown option: $1" ;;
    *) files+=("$1") ;;
  esac
  shift
done
```

Each round deals with `$1` and then `shift` removes it, so the next argument becomes `$1`. `-o`
belongs together with the argument after it, so its branch shifts once more. The order of the
branches is important: `-*` fits every option and has to come after the known ones.

`${1#*=}` removes the shortest piece up to an `=`. With `##`, a name like `a=b.txt` would lose its
beginning.

The files go into an array, so names with spaces stay in one piece. Whoever needs a file that is
really called `-v` writes `--` before it, as with `rm` and `grep`. For the same reason, the script
calls `cat -- "$file"`: what it accepted as a name shouldn't become an option of the next command.

Why check everything before the first byte is written? `> book.txt` empties the file at once. If the
script only then finds out that a chapter is missing, the old book is gone and the new one is
incomplete.

What about `getopts`? It is shorter and understands `-vo FILE`, but it stops at the first argument
that isn't an option, and doesn't know long options. For options in front of the files it is the
better choice:

```sh
while getopts 'vo:' option; do
  case $option in
    v) verbose=yes ;;
    o) output=$OPTARG ;;
    *) exit 2 ;;
  esac
done
shift $((OPTIND - 1))
```
