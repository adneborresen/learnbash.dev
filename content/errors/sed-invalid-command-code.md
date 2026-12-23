---
title: "sed: invalid command code"
description: On a Mac, sed -i needs the ending for a backup copy, and takes your command for it. Write sed -i '' or sed -i.bak.
category: Running commands
keywords: ["extra characters at the end of n command", "extra characters at the end of d command", "extra characters at the end of p command", "extra characters at the end of h command", "expects \\ followed by text", "unterminated substitute pattern", "undefined label", "unused label", "sed: can't read s/", "sed -i mac", "sed in place macos", "replace text in file mac"]
related: [commands/sed, guides/linux-and-macos, errors/sed-unknown-option, howto/replace-text-in-many-files, howto/change-a-setting-in-a-file]
exercises: [edit-the-file-itself]
setup: |
  printf 'mode=test\nport=80\n' > file.txt
  printf 'mode=test\nname=shop\n' > notes.txt
  printf 'lamp\ndesk\nchair\n' > names.txt
---

## What it means

You're on a Mac, and typed what works on Linux:

```
% sed -i 's/test/live/' file.txt
sed: 1: "file.txt": invalid command code f
```

`-i` changes the file itself and can keep a copy of the old one. On a Mac, the ending for this copy is a word of its
own, and it can't be left out. So `sed` takes `s/test/live/` for the ending, and the next word, the file name, for the
command. A command called `f` doesn't exist. Nothing was changed.

(This practice machine is a Linux with GNU `sed`, so it can't show the messages of a Mac. We tried them with a `sed`
built from Apple's source code.)

## The fix

An empty ending means "no copy":

```sh
sed -i '' 's/test/live/' file.txt
```

There must be a space between `-i` and `''`. In `-i''`, the shell removes the empty quotes, and you're back at the start.

## The same mistake, other messages

What you see depends only on the first letters of the file name, because `sed` tries to read it as a command:

| Name of the file | Message |
|---|---|
| `./shop.conf`, `.env` | `invalid command code .` |
| `README.md` | `invalid command code R` |
| `notes.txt`, `prices.csv`, `data.csv` | `extra characters at the end of n command`, or `p`, or `d` |
| `index.html`, `config.yml`, `app.js` | `command i expects \ followed by text`, or `c`, or `a` |
| `test.txt`, `build.gradle` | `undefined label 'est.txt'` |
| `shop.conf` | `unterminated substitute pattern` |
| `/etc/hosts` | `extra characters at the end of h command` |
| `/Users/ada/shop.conf` | `command a expects \ followed by text` |

In the last two, `sed` reads `/etc/` and `/Users/` as a search pattern, and the letter behind it as the command.

So there's no mistake in `s/test/live/`. If the word in double quotes is the name of your file, it's about `-i`.

## One line for Mac and Linux

The form with `''` fails on Linux in turn. There, the ending belongs directly to `-i`, so the empty word is taken for the
command and `s/test/live/` for a file:

```run
sed -i '' 's/test/live/' file.txt
```

```output
sed: can't read s/test/live/: No such file or directory
```

With an ending right behind `-i`, both understand it:

```run
sed -i.bak 's/test/live/' file.txt
cat file.txt
ls file*
```

```output
mode=live
port=80
file.txt  file.txt.bak
```

You get a copy, which you may delete when all is well: `rm file.txt.bak`.

You can also do without `-i`. Write the result to a new file, and replace the old one only if that worked:

```run
sed 's/test/live/' notes.txt > notes.new && mv notes.new notes.txt
cat notes.txt
```

```output
mode=live
name=shop
```

If the file is a script, make it executable again afterwards: the new file doesn't have the permissions of the old one.

## Use the same sed as on Linux

With [Homebrew](https://brew.sh), your Mac gets GNU `sed`, under the name `gsed`:

```sh
brew install gnu-sed
gsed -i 's/test/live/' file.txt
```

That's for your own terminal. In a script for colleagues, `-i.bak` is better.

Not sure which one answers to `sed`? Only the GNU version knows this option:

```run
sed --version | head -n 1
```

```output
sed (GNU sed) …
```

## When it isn't about -i

If your own command stands in the double quotes, and not the file, the two versions read this command differently:

```
% sed '/port/{p;d}' file.txt
sed: 1: "/port/{p;d}": extra characters at the end of d command
```

| Works with GNU `sed` | Works with both |
|---|---|
| `sed '/port/{p;d}'` | `sed '/port/{p;d;}'`, with `;` before `}` |
| `sed ':a;N;$!ba;s/\n/,/g'` | `sed -e ':a' -e 'N;$!ba' -e 's/\n/,/g'` |
| `sed '2i new line'` | `sed '2i\` and the text on a line of its own |

The second one joins all lines. On a Mac, the name of a label such as `:a` goes on to the end of the line, so
everything behind it counts as part of the name, and the message is `unused label` or `undefined label`. Each `-e`
begins a new line:

```run
sed -e ':a' -e 'N;$!ba' -e 's/\n/,/g' names.txt
```

```output
lamp,desk,chair
```

For this job, `paste -sd, names.txt` is shorter and does the same on both. More such differences are in [What is
different on a Mac](/guides/linux-and-macos/).

## Usual mistakes

- **`sed -i -e 's/test/live/' file.txt`** on a Mac. There's no message, and the file is changed. But now `-e` is the
  ending, and there is a second file called `file.txt-e`.
- **The option behind the command.** `sed 's/test/live/' -i file.txt` works on Linux. A Mac wants options first, and says
  `-i: No such file or directory`.
- **`sed -i ''` in a script that also runs on a server or in CI.** There it fails with `can't read`. Use `-i.bak`.
