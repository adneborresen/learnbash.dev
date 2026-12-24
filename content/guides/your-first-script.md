---
title: Write and run your first script
description: "Put commands into a file, run the file with bash or by its name, give it values, and what to do when it says Permission denied or command not found."
category: Start here
keywords: [run a bash script, how to run a script, create a bash script, write a bash script, execute sh file, run .sh file, my first script, run a script, hello world bash, ./script.sh, run script, shell script tutorial]
related: [syntax/shebang, howto/run-a-script-from-anywhere, guides/script-template, guides/first-ten-commands, errors/permission-denied, guides/project-ideas, howto/check-the-arguments, guides/debug-a-script]
exercises: [save-your-commands, script-wont-start]
setup: |
  mkdir -p shop
  printf 'lamp,29.90\ndesk,99.00\nchair,45.50\n' > shop/prices.csv
---

A script is a text file with commands. Instead of typing them again every day, you run the file.

## The shortest way

1. Open a new file in an editor: `nano hello.sh`
2. Write these lines, save with Ctrl+O and Enter, and leave with Ctrl+X:

   ```sh
   #!/bin/bash
   echo "Hello, today is $(date +%A)."
   ```

3. Run it:

   ```sh
   bash hello.sh
   ```

That's all. In the [playground](/playground/), the editor and the terminal are next to each other, and there's nothing to install. On your own
computer, you first need [a terminal](/guides/open-a-terminal/).

So that the examples below work with a click, they write the file with `cat`. What's between the two `END` goes into the file:

```run
cat > hello.sh <<'END'
#!/bin/bash
echo "Hello from a script."
END
bash hello.sh
```

```output
Hello from a script.
```

Any text editor will do, also one with a window. A word processor won't: it saves more than the text.

## Run it by its name

With `bash hello.sh`, you say which program reads the file. To start it like a command, do two things once:

- The first line must be `#!/bin/bash`. It [says what runs the file](/syntax/shebang/).
- The file needs the permission to be run. `chmod +x` gives it.

```run
chmod +x hello.sh
./hello.sh
```

```output
Hello from a script.
```

`./` means "in this folder". Without it, Bash looks only [in the folders for programs](/guides/where-commands-come-from/), and your folder isn't
one of them:

```run
hello.sh
```

```output
-bash: hello.sh: command not found
```

| How you start it | What happens |
|---|---|
| `bash hello.sh` | Bash reads the file. Works without `chmod` |
| `./hello.sh` | The first line decides what runs it. Needs `chmod +x` |
| `~/scripts/hello.sh` | The same from any folder, with the path in front |
| `hello` | From any folder without a path, after [a small preparation](/howto/run-a-script-from-anywhere/) |
| `source hello.sh` | Your terminal itself runs the lines. For [settings](/commands/source/), not for scripts |
| `sh hello.sh` | Often not Bash. [Don't](/guides/bash-sh-zsh/) |

## Let it do something useful

This script makes a copy of a file and puts today's date into the name:

```run
cat > keep.sh <<'END'
#!/bin/bash
# Makes a copy of a file, with today's date in the name.
file=$1
if [[ ! -f $file ]]; then
  echo "usage: ./keep.sh FILE" >&2
  exit 1
fi
cp "$file" "$file.$(date +%F)"
echo "kept $file"
END
chmod +x keep.sh
./keep.sh shop/prices.csv
ls shop
```

```output
kept shop/prices.csv
prices.csv  prices.csv.…
```

| Line | What it does |
|---|---|
| `# Makes a copy …` | A [comment](/syntax/comments/), for people. Bash skips it |
| `file=$1` | Takes [what you wrote after the name](/syntax/positional-parameters/) and gives it a name. No spaces around the `=` |
| `if [[ ! -f $file ]]` | Is there no such file? [More questions like this](/syntax/file-tests/) |
| `>&2` | Prints it as an [error message](/guides/output-errors-and-pipes/) |
| `exit 1` | Stops here. A number other than 0 [says that it failed](/syntax/exit-status/) |
| `"$file.$(date +%F)"` | The name, a dot, and what `date +%F` prints. The [quotes](/guides/quoting/) keep names with spaces together |

Try what happens without a file:

```run
./keep.sh
```

```output
usage: ./keep.sh FILE
```

## How to write your own

1. **Type the commands in the terminal first**, one at a time, until they do what you want. The up arrow brings back what you typed.
2. **Copy the ones that worked** into a file, below `#!/bin/bash`.
3. **Replace what changes** by a variable or by `$1`.
4. **Run it after every two or three new lines**, not after fifty. Then you know where a mistake is.
5. **Try it on copies**, with an empty file, and with a name that contains a space.

## When it doesn't run

| Message | Do this |
|---|---|
| [`Permission denied`](/errors/permission-denied/#your-own-script) | `chmod +x hello.sh`, or `bash hello.sh` |
| [`command not found`](/errors/command-not-found/) | Write `./` in front of the name. If it's about a word *in* the script: a typing mistake, or spaces around a `=` |
| [`No such file or directory`](/errors/no-such-file-or-directory/) | You're in another folder. `pwd` and `ls` show where |
| [`bad interpreter`](/errors/bad-interpreter/) or `$'\r'` | The file comes from Windows, or the first line has a mistake |
| [`syntax error near unexpected token`](/errors/unexpected-token/) | Something is missing: a `;`, a `then`, a quote. The mistake is often one line above |
| [`unexpected end of file`](/errors/unexpected-end-of-file/) | A `fi`, a `done` or a quote is missing somewhere above |

`bash -x hello.sh` shows each line [before it runs](/guides/debug-a-script/).

## What next?

- The [course](/) has a whole part about scripts, with a real terminal and exercises that check themselves.
- [Ideas for your own scripts](/guides/project-ideas/), and [the classics from every course](/guides/classic-exercises/) with solutions.
- [A template](/guides/script-template/) for scripts that others will use too, and how to [run one every night](/guides/cron/).
