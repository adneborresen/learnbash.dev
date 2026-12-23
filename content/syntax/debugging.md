---
title: "Find mistakes: `bash -x`, `bash -n`"
description: See which commands a script really runs, with which values, and find syntax errors without running it.
category: Script options
keywords: [debug bash script, trace script, "set -x", "bash -x", verbose, print commands, find error in script, check syntax, shellcheck, stack trace, FUNCNAME]
related: [guides/debug-a-script, commands/set, syntax/strict-mode, syntax/trap, errors/unexpected-end-of-file]
exercises: [watch-it-think, spot-the-typo]
setup: |
  cat > sale.sh <<'EOF'
  #!/bin/bash
  price=$1
  discount=10
  if [[ $price > 50 ]]; then
    price=$(( price - discount ))
  fi
  echo "price: $price"
  EOF
  cat > broken.sh <<'EOF'
  #!/bin/bash
  for file in *.txt; do
    echo "$file"
  EOF
---

## See what the script does

This script should take 10 off prices above 50. For 140 it doesn't:

```run
cat sale.sh
bash sale.sh 140
```

```output
#!/bin/bash
price=$1
discount=10
if [[ $price > 50 ]]; then
  price=$(( price - discount ))
fi
echo "price: $price"
price: 140
```

`bash -x` prints each command before it runs, with the variables filled in, after a `+`:

```run
bash -x sale.sh 140
```

```output
+ price=140
+ discount=10
+ [[ 140 > 50 ]]
+ echo 'price: 140'
price: 140
```

`140 > 50` was false, and the line with the discount never ran. That's the place to look: `>` in `[[ ]]` compares
text, and `1` comes before `5`. `(( price > 50 ))` is right.

## Only one part

`set -x` switches the output on, `set +x` off:

```run
set -x
name="May report"
touch "$name.txt"
set +x
```

```output
+ name='May report'
+ touch 'May report.txt'
+ set +x
```

The quotes in the output show where each argument starts and ends. That makes missing quotes easy to find.

The lines go to the error output. To collect them in a file, use `bash -x sale.sh 2> trace.txt`.

## With line numbers

`PS4` is the text in front of each line:

```run
PS4='+ line $LINENO: ' bash -x sale.sh 20
```

```output
+ line 2: price=20
+ line 3: discount=10
+ line 4: [[ 20 > 50 ]]
+ line 7: echo 'price: 20'
price: 20
```

## Who called this function?

In a longer script, a message says that something is wrong, but not how the script got there. Bash remembers the way: `FUNCNAME` holds the names
of the functions that are running, the newest first, and `BASH_LINENO` the lines from which they were called.

```run
cat > send.sh <<'END'
#!/bin/bash
fail() {
  echo "error: $1" >&2
  for ((i = 1; i < ${#FUNCNAME[@]}; i++)); do
    echo "  in ${FUNCNAME[i]}, called from line ${BASH_LINENO[i]}" >&2
  done
  exit 1
}
weigh() { [[ -f $1 ]] || fail "no file $1"; }
send_all() {
  weigh "parcel 7"
}
send_all
END
bash send.sh
```

```output
error: no file parcel 7
  in weigh, called from line 11
  in send_all, called from line 13
  in main, called from line 0
```

`main` is the script itself. Other languages call such a list a *stack trace*.

## Find syntax errors

`bash -n` reads a script without running it. It prints nothing if all is well.

```run
bash -n broken.sh
```

```output
broken.sh: line 4: syntax error: unexpected end of file
```

The number is the line where Bash *noticed* it. The cause is earlier: here, the `done` of the loop is missing. An
unclosed quote is also reported far below the place where it was opened.

`bash -n` doesn't find misspelt commands or wrong conditions. [ShellCheck](https://www.shellcheck.net/) finds many
of those, and explains them. It's a separate program, and also a web page to paste a script into.

## What's in this variable?

`echo` hides spaces and line breaks. `declare -p` shows the value exactly, for arrays too:

```run
name=$'lamp \r'
files=(a.txt "May report.txt")
declare -p name files
```

```output
declare -- name=$'lamp \r'
declare -a files=([0]="a.txt" [1]="May report.txt")
```

The space and the `\r`, from a Windows file, would be invisible with `echo`.

## Make it stop where it breaks

A script that goes on after an error fails somewhere else, later. With `set -euo pipefail` at the top it stops at
the first one. See [Strict mode](/syntax/strict-mode/).

## Usual mistakes

- **Changing several things at once.** Change one, run it again, look.
- **`bash -x script.sh | less`** shows only the normal output in `less`. Write `bash -x script.sh 2>&1 | less`.
- **Passwords in the trace.** `set -x` prints them like every other value. Put `set +x` before such lines,
  and don't leave traces lying around.
- **Debugging the wrong file.** `type -a name` shows which script really runs.
- **`sh -x script.sh`** runs the script with another shell, and shows errors that Bash wouldn't have.
