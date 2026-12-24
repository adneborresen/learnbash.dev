---
title: How do I fix a terminal that shows garbage?
description: "Type reset when letters turn into strange signs, stty sane when you can't see what you type, and find out what ^M, ^[[A or Ã© mean."
category: Programs and the machine
keywords: [terminal broken, strange characters, weird symbols, reset terminal, stty sane, can't see what I type, "^M", "^[[A", encoding, question marks, garbled output]
related: [guides/keyboard-shortcuts, howto/windows-line-endings, commands/iconv, commands/strings, howto/change-the-prompt, commands/clear]
exercises: []
setup: |
  printf 'Jos\351;Oslo\nZo\353;Leeds\n' > customers.txt
  printf '\033[31mERROR\033[0m card refused\n' > app.log
---

```sh
reset
```

Type it and press Enter, even if you can't read the letters. If Enter only shows `^M`, press Ctrl+J instead.

A terminal takes some characters as commands: change the colour, move the cursor, use another set of signs. When you
print a file that isn't text, such as a picture, some of them are in it by accident. Try it. After this line, small letters
appear as lines and corners:

```run
printf '\e(0'
```

`reset` clears the screen and puts everything back:

```run
reset
```

## You type and see nothing

Often a program asked for a password and was interrupted. It had switched off the display of your keys, like this:

```run
stty -echo
```

What you type now still arrives. Switch it on again, without seeing it:

```run
stty sane
```

If nothing helps at all, press Ctrl+Q: Ctrl+S stops the output until then.

## What the signs mean

| You see | It is | What helps |
|---|---|---|
| `^M` at the ends of lines | a file from Windows | [remove the `\r`](/howto/windows-line-endings/) |
| `^[[A` when you press Up | a shell without a history, such as plain `sh` | start `bash` |
| `ESC[31m` in `less` | colours | `less -R` |
| `35;40;12M` when you move the mouse, `^[[200~` when you paste | a program ended without tidying up | `reset` |
| Long lines write over themselves | colours in your prompt without `\[ \]` | [correct the prompt](/howto/change-the-prompt/) |
| `Ã©` instead of `é` | UTF-8, read as an older encoding | set the terminal to UTF-8 |
| `�` instead of `é` | an older encoding, read as UTF-8 | convert the file, see below |

## Accents are broken in one file

Then the terminal is fine, and the file is in another encoding. Convert it to UTF-8:

```run
iconv -f ISO-8859-1 -t UTF-8 customers.txt
```

```output
José;Oslo
Zoë;Leeds
```

## Look without risk

`less` warns before it shows a file that isn't text, and `cat -v` shows the special characters instead of sending them to
the terminal. `^[` is the one that starts most commands:

```run
cat -v app.log
```

```output
^[[31mERROR^[[0m card refused
```
