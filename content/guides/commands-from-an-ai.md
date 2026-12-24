---
title: "Commands from an AI or a web page: check them first"
description: "An AI answers in seconds, and sounds just as sure when it's wrong. How to read a command, try it without danger, and ask so that the answer fits."
category: Start here
keywords: [chatgpt, ai, llm, copilot, ai generated script, is this command safe, dangerous commands, copy and paste from the internet, check a script before running it, stack overflow, vibe coding, should i learn bash]
related: [guides/get-help, guides/pitfalls, guides/test-your-scripts, guides/secure-scripts, howto/recover-a-deleted-file, guides/debug-a-script, guides/characters-and-bytes]
exercises: []
setup: |
  mkdir -p site/logs site/reports 'old files'
  touch -d '60 days ago' site/logs/access-1.log site/logs/access-2.log site/reports/catalog.pdf
  touch site/logs/access-3.log 'old files/draft.txt' orders.csv
  printf '#!/bin/bash\n# Empties a folder\ncd $1\nrm -rf *\n' > empty.sh
---

Before you press Enter on a line that you didn't write:

1. **Know what each part does.** Paste it into [Explain a command](/explain/), or look it up in the [reference](/reference/).
2. **Find what it changes.** Deletes, overwrites, installs, or only prints?
3. **Take the danger out,** and look at what it would have done.
4. **Try it on a copy,** in the [playground](/playground/) or in a [container](/guides/docker-basics/).
5. **Only then** run the real thing. For important files, [with a backup](/guides/backups/).

For a line that only shows something, step 1 is enough. The more it can break, the more of the other steps it deserves.

## Parts that need a second look

| In the command | Why |
|---|---|
| `rm`, `-delete`, `shred` | [Nothing brings the files back](/howto/recover-a-deleted-file/) |
| `>` before a file name | [Empties the file](/syntax/redirect-output/) first, also when the command fails |
| `mv`, `cp`, `sed -i`, `tar -x` | Overwrite files without asking |
| `dd`, `mkfs`, `fdisk`, anything with `/dev/` | Can overwrite a whole disk |
| `sudo` | Takes away the last protection. Does this really need it? |
| `chmod 777`, `chmod -R`, `chown -R` | Open files for everybody, or lock you out. [What 777 allows](/chmod/#777) |
| `curl … \| bash` | Runs something that you haven't seen. [Download it and read it](/guides/package-managers/) |
| `*`, `$NAME`, `$(…)` | The command gets something else than what is written there |
| `2> /dev/null`, `\|\| true`, `-y`, `--force`, `-k` | Hide the errors, or answer the questions that should have protected you |

## Take the danger out first

You asked for a command that deletes the logs that are older than 30 days. The answer:

```sh
find site -name '*log*' -mtime +30 -delete
```

Put `-print` in the place of `-delete`. Everything else stays the same:

```run
find site -name '*log*' -mtime +30 -print | sort
```

```output
site/logs/access-1.log
site/logs/access-2.log
site/reports/catalog.pdf
```

The catalogue isn't a log. Its name only contains these letters. With `'*.log'`, the command does what you wanted, and you've found out
before it was too late.

| Instead of | First |
|---|---|
| `find … -delete`, `find … -exec rm {} +` | `find … -print` |
| `rm *.tmp` | `ls *.tmp` |
| `sed -i 's/a/b/' FILE` | `sed 's/a/b/' FILE`, or `… \| diff FILE -` |
| `rsync`, `apt`, `git clean` | the same with `-nv` for `rsync`, `-n` for `git clean`, `-s` for `apt` |
| `mv "$file" "$new"` in a loop | `echo mv "$file" "$new"` |

`echo` in front protects only the first command. What comes after `&&`, `;` or `|` really runs, and so does everything in `$( )`. A `>` still
empties the file.

## A whole script

Read it from top to bottom. If you don't understand a line, you can't know whether it's right. This one was the answer to "a script that
empties a folder":

```run
cat empty.sh
bash -n empty.sh && echo "no syntax errors"
```

```output
#!/bin/bash
# Empties a folder
cd $1
rm -rf *
no syntax errors
```

`bash -n` finds only [mistakes in the grammar](/syntax/debugging/). Now a trial with a folder that has a space in its name, among files that
may be lost:

```run
mkdir trial
touch trial/important.txt
cd trial
bash ../empty.sh "../old files"
ls -A . "../old files"
cd ..
```

```output
../empty.sh: line 3: cd: too many arguments
.:

'../old files':
draft.txt
```

`cd` failed, the script went on, and `rm` deleted everything in the folder where you were. `important.txt` is gone, and the old files are
still there. Two quotes and a check would have prevented it:

```sh
cd "${1:?which folder?}" || exit 1
```

`:?` [stops the script](/syntax/default-values/) if nothing was given. Without it, `cd ""` stays where it is in most versions of Bash, and `rm` empties the wrong folder again.

Programs find such lines too. Press **Look for mistakes** in the [playground](/playground/), or use
[ShellCheck](/guides/test-your-scripts/) on your computer. What they can't answer, ask yourself:

- Which values go in, and what happens with an empty one, one with spaces, or one that doesn't exist?
- What if the script stops in the middle, or runs twice?
- Does it say when something fails, or is that hidden?

## What an AI typically gets wrong

It puts together what usually stands in such places. Mostly that's right. When it isn't, the answer looks just as good. For example, it names
options that don't exist, but sound as if they should. Ask the program itself:

```run
ls --help | grep -e '--newest' || echo "there's no such option"
```

```output
there's no such option
```

Also look for these:

- **Another system.** `sed -i ''` is for a Mac, `apt` isn't on Fedora, and a server from 2016 has an [older Bash](/guides/bash-versions/).
- **Names of packages that nobody has published,** or that somebody has published since, because AIs keep suggesting them. Look at the
  package's page before you install something that you've never heard of.
- **No quotes around variables,** `for f in $(ls)`, no check after `cd`: [the usual mistakes](/guides/pitfalls/), since they're in so many
  examples that it has learned from.
- **Too much power.** `sudo` and `777` make the error message go away, and with it the protection.
- **An explanation that doesn't fit the command.** If the two say different things, believe the command.

"Are you sure?" is no test. It often apologises and changes a right answer. Run it on a copy, or read the manual.

## Ask so that the answer fits

Say what a colleague would have to know too:

- Your system and versions: the first lines of `cat /etc/os-release` and `bash --version`.
- What you want in the end, not only the step at which you're stuck.
- The exact command and the whole error message, copied, not retold.
- Three lines of the input, and what should come out.

Then ask further: "Explain each part." "What happens if a file name has a space in it?" "What does it do to my files, and how do I undo it?"
"Is there a way without `sudo`?" The answers show whether you can use it.

**Don't paste what others mustn't see:** passwords, keys, tokens, addresses of customers, the names of your servers. Look through logs and
settings before you copy them, and replace such parts. A key that you've pasted by mistake has to be changed.

## When it runs commands by itself

Some assistants work in your terminal: they read files, run commands, and look at the result. Then you have to prepare the place, not only read the
answer:

- Let it ask before each command that changes something, and really read what it asks.
- Work in a [Git project](/guides/git-basics/) and commit first. Then `git status` lists the files that
  it has changed or made, `git diff` shows the changed lines, and you can go back.
- A container, a virtual machine or a user account of its own limits what a mistake can reach. Never give it a root shell, and no keys for the live
  server.

## Is it still worth learning Bash?

Yes, and this page is the reason. Somebody has to see that `*log*` finds the catalogue. That takes less than writing everything yourself:
you have to know [quoting](/guides/quoting/), [wildcards](/syntax/glob/), [pipes and redirections](/guides/output-errors-and-pipes/), and what
the twenty most used commands do. The [course](/) teaches exactly that, and in the machine of this site you can break things as often as you want.

Use the AI for learning too: write your solution first, then ask what it would do differently, and why.
