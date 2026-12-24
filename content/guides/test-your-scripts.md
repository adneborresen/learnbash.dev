---
title: Test your scripts
description: "Find mistakes before others do: ShellCheck, bash -n, a few lines of test functions, a throwaway folder, and Bats for more."
category: Write better scripts
keywords: [shellcheck, unit test bash, bats, lint shell script, assert, test functions, dry run, continuous integration, bash testing framework, mock command]
related: [guides/debug-a-script, guides/script-template, commands/source, commands/mktemp, guides/pitfalls, guides/scripts-in-containers-and-ci, guides/bash-or-python, guides/style-guide]
exercises: [prove-it, spot-the-typo, a-test-runner]
setup: |
  cat > prices.sh <<'EOF'
  #!/usr/bin/env bash
  # Prices in cents.

  # with_tax CENTS PERCENT: the price with tax, rounded to whole cents
  with_tax() {
    echo $(( ($1 * (100 + $2) + 50) / 100 ))
  }

  # is_price TEXT: succeeds if TEXT is a whole number of cents
  is_price() {
    [[ $1 =~ ^[0-9]+$ ]]
  }

  main() {
    is_price "$1" || { echo "not a price: $1" >&2; return 1; }
    with_tax "$1" 25
  }

  if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    main "$@"
  fi
  EOF
  cat > archive.sh <<'EOF'
  #!/usr/bin/env bash
  # archive.sh FOLDER: moves its *.txt files into FOLDER/archive
  set -euo pipefail
  shopt -s nullglob
  cd "$1"
  files=(*.txt)
  if (( ${#files[@]} == 0 )); then echo "nothing to do"; exit 0; fi
  mkdir -p archive
  mv -n -- "${files[@]}" archive/
  echo "moved ${#files[@]}"
  EOF
---

You test every script anyway: you run it and look. That tells you it works today, with this input.
The next steps cost little, and still protect you when somebody changes the script in a year.

## 1. Let ShellCheck read it

[ShellCheck](https://www.shellcheck.net) reads a script without running it and knows hundreds of
typical mistakes. Take this one:

```sh
#!/bin/bash
folder=$1
cd $folder
for f in $(ls *.csv); do
  if [ $(wc -l < $f) > 100 ]; then echo "$f is long"; fi
done
```

ShellCheck finds something wrong in three of its lines. This is what it says about the first:

```
In long.sh line 3:
cd $folder
^--------^ SC2164 (warning): Use 'cd ... || exit' or 'cd ... || return' in case cd fails.
   ^-----^ SC2086 (info): Double quote to prevent globbing and word splitting.
```

Each message has a number, and the page for it (`https://www.shellcheck.net/wiki/SC2086`) explains
the problem with examples. Read a few of them: it's one of the best ways to learn Bash.

You can paste a script into the website, or install it: `sudo apt install shellcheck`,
`brew install shellcheck`. Then `shellcheck long.sh`. [Most editors](/guides/style-guide/#in-the-editor) have an extension that shows
the messages while you type. It isn't on this machine.

If you have a good reason to ignore a message, say so in the line above:

```sh
# shellcheck disable=SC2086  # $options is split on purpose
```

## 2. Check the syntax

`bash -n` needs no installation. It only finds what Bash can't read at all, such as a missing `fi`
or quote:

```run
bash -n prices.sh && echo "syntax is fine"
```

```output
syntax is fine
```

## 3. Try the unusual cases

Most bugs aren't in the case you had in mind. Try each of these once:

| Try | Because |
|---|---|
| No argument, too many arguments | Does it say what it needs? |
| A name with a space in it | Is every variable quoted? |
| An empty file, an empty folder | Does a wildcard match nothing? |
| A file that doesn't exist | Does it stop, with a status that isn't 0? |
| Start it from another folder | Does it rely on where you are? |
| Run it a second time | Does it do damage, or do things twice? |

## 4. Write the tests down

A test is a small script that calls yours and compares. To test functions one by one, the file must
be loadable without doing its work. These lines at the end of `prices.sh` see to that:

```run
tail -n 3 prices.sh
```

```output
if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  main "$@"
fi
```

They mean: only run `main` if the file was started, not if another script reads it with
[`source`](/commands/source/). Now the tests, with one helper function:

```run
cat > test-prices.sh <<'END'
#!/usr/bin/env bash
. ./prices.sh
failed=0

# equal WHAT EXPECTED ACTUAL
equal() {
  if [[ $2 == "$3" ]]; then
    echo "ok    $1"
  else
    echo "FAIL  $1: expected [$2], got [$3]"
    failed=$(( failed + 1 ))
  fi
}

equal "adds tax" 1250 "$(with_tax 1000 25)"
equal "rounds up" 13 "$(with_tax 10 25)"
equal "zero stays zero" 0 "$(with_tax 0 25)"

is_price 1000; equal "a number is a price" 0 "$?"
is_price "10 kr"; equal "text is not a price" 1 "$?"
is_price ""; equal "nothing is not a price" 1 "$?"

echo "$failed failed"
(( failed == 0 ))
END
bash test-prices.sh
```

```output
ok    adds tax
ok    rounds up
ok    zero stays zero
ok    a number is a price
ok    text is not a price
ok    nothing is not a price
0 failed
```

The last line gives the test an exit status, so other programs can use the result.

**See each test fail once.** A test that can't fail proves nothing. Break the script on purpose:

```run
cp prices.sh prices.good
sed -i 's/ + 50//' prices.sh
bash test-prices.sh | grep -v ok
mv prices.good prices.sh
bash test-prices.sh | tail -n 1
```

```output
FAIL  rounds up: expected [13], got [12]
1 failed
0 failed
```

The helper shows what was expected and what came. That saves you the first step of finding out why.

## 5. Test the whole script in a throwaway folder

A script that changes files needs a place where it may do that. Make one with
[`mktemp -d`](/commands/mktemp/), put in what the test needs, run the script, look at what's there
afterwards:

```run
cat > test-archive.sh <<'END'
#!/usr/bin/env bash
set -eu
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
touch "$dir/a b.txt" "$dir/notes.txt" "$dir/photo.jpg"

out=$(bash archive.sh "$dir")
[[ $out == "moved 2" ]]           || { echo "FAIL: said $out"; exit 1; }
[[ -f "$dir/archive/a b.txt" ]]   || { echo "FAIL: space"; exit 1; }
[[ -f "$dir/photo.jpg" ]]         || { echo "FAIL: photo gone"; exit 1; }

out=$(bash archive.sh "$dir")
[[ $out == "nothing to do" ]]     || { echo "FAIL: second run"; exit 1; }
echo "ok"
END
bash test-archive.sh
```

```output
ok
```

The test covers a space in a name, a file that must stay, and a second run. `trap` removes the
folder, also when a test fails.

To test how a script calls a dangerous or slow command, put a small fake with the same name into a
folder, and that folder at the front of `PATH`. A fake `ssh` can write its arguments to a file, and
the test reads them.

## Bats, when there are many tests

[Bats](https://bats-core.readthedocs.io) is a test program for Bash. Each test has a name, runs on
its own, and every line in it must succeed:

```sh
@test "adds tax" {
  run bash prices.sh 1000
  [ "$status" -eq 0 ]
  [ "$output" = "1250" ]
}
```

`run` calls the command and keeps its output and status. `bats tests/` runs all files that end in
`.bats` and prints a summary. For one script, a file like the one above is enough. When you have
several, Bats saves work. It isn't on this machine either: `sudo apt install bats`,
`brew install bats-core`.

## Let a machine do it

Tests are only useful if somebody runs them. In a Git repository, let the server do it for every
change. For GitHub, this is the whole file `.github/workflows/test.yml`:

```yaml
on: push
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - run: shellcheck *.sh
      - run: bash test-prices.sh
```

## How much is enough?

A script of ten lines for yourself: ShellCheck, and one try. A script that deletes, moves or pays
something: tests for the normal case, for the strange names, for the second run and for each error
you check. And for every mistake that somebody finds later, first a test that shows it, then the
repair. It won't come back.
