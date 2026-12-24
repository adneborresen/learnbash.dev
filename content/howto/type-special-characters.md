---
title: How do I type a pipe, a tilde, a backslash or a brace on my keyboard?
description: "The keys for the pipe, tilde, backslash, backtick, braces and brackets on 20 keyboards, with Windows, Linux and a Mac, and what to do if nothing appears."
category: Programs and the machine
keywords: [pipe on keyboard, tilde on keyboard, type backslash on mac, curly braces keyboard, backtick key, altgr, keyboard layout, change keyboard layout linux, setxkbmap, dead keys, german keyboard, hash key mac]
related: [guides/symbols, guides/keyboard-shortcuts, guides/open-a-terminal, howto/copy-to-the-clipboard, syntax/quoting, guides/characters-and-bytes]
exercises: []
---

It depends on the keyboard. In the tables, `AltGr+7` means: hold AltGr, the key to the right of the space bar, and press 7.
A key has the name of what it types without Shift, only the number keys are always called 1 to 0.

If nothing appears, or only with the next letter, [press the space bar](#nothing-appears).

On a phone or tablet, tap the keys above the terminal of this site.

## Windows and Linux

| Keyboard | `\|` | `\` | `~` | `` ` `` | `{` `}` | `[` `]` | `#` | `@` | `$` |
|---|---|---|---|---|---|---|---|---|---|
| Belgian | `AltGr+1` | `AltGr+<` | `AltGr+=` | `AltGr+µ` | `AltGr+9` `AltGr+0` | `AltGr+^` `AltGr+$` | `AltGr+3` | `AltGr+2` | `$` |
| Brazilian | `Shift+\` | `\` | `~` | `Shift+´` | `Shift+[` `Shift+]` | `[` `]` | `Shift+3` | `Shift+2` | `Shift+4` |
| Czech | `AltGr+W` | `AltGr+Q` | `AltGr+1`, Linux `AltGr+A` | `AltGr+7`, Linux `AltGr+H` | `AltGr+B` `AltGr+N` | `AltGr+F` `AltGr+G` | `AltGr+X` | `AltGr+V` | `AltGr+Ů`, Linux `AltGr+4` |
| Danish | `AltGr+´` | `AltGr+<` | `AltGr+¨` | `Shift+´` | `AltGr+7` `AltGr+0` | `AltGr+8` `AltGr+9` | `Shift+3` | `AltGr+2` | `AltGr+4` |
| French | `AltGr+6` | `AltGr+8` | `AltGr+2` | `AltGr+7` | `AltGr+4` `AltGr+=` | `AltGr+5` `AltGr+)` | `AltGr+3` | `AltGr+0` | `$` |
| German | `AltGr+<` | `AltGr+ß` | `AltGr++` | `Shift+´` | `AltGr+7` `AltGr+0` | `AltGr+8` `AltGr+9` | `#` | `AltGr+Q` | `Shift+4` |
| Hungarian | `AltGr+W` | `AltGr+Q` | `AltGr+1` | `AltGr+7` | `AltGr+B` `AltGr+N` | `AltGr+F` `AltGr+G` | `AltGr+X` | `AltGr+V` | `AltGr+É` |
| Italian | `Shift+\` | `\` | [none](#italian-on-windows), Linux `AltGr+Ì` | [none](#italian-on-windows), Linux `AltGr+'` | `AltGr+Shift+È` `AltGr+Shift++` | `AltGr+È` `AltGr++` | `AltGr+À` | `AltGr+Ò` | `Shift+4` |
| Norwegian | `\|` | `\` | `AltGr+¨` | `Shift+\` | `AltGr+7` `AltGr+0` | `AltGr+8` `AltGr+9` | `Shift+3` | `AltGr+2` | `AltGr+4` |
| Portuguese | `Shift+\` | `\` | `~` | `Shift+´` | `AltGr+7` `AltGr+0` | `AltGr+8` `AltGr+9` | `Shift+3` | `AltGr+2` | `Shift+4` |
| Spanish | `AltGr+1` | `AltGr+º` | `AltGr+4` | `` ` `` | `AltGr+´` `AltGr+Ç` | `` AltGr+` `` `AltGr++` | `AltGr+3` | `AltGr+2` | `Shift+4` |
| Spanish, Latin America | `\|` | `AltGr+'` | `AltGr++` | `AltGr+}` | `{` `}` | `Shift+{` `Shift+}` | `Shift+3` | `AltGr+Q` | `Shift+4` |
| Swedish, Finnish | `AltGr+<` | `AltGr++` | `AltGr+¨` | `Shift+´` | `AltGr+7` `AltGr+0` | `AltGr+8` `AltGr+9` | `Shift+3` | `AltGr+2` | `AltGr+4` |
| Swiss | `AltGr+7` | `AltGr+<` | `AltGr+^` | `Shift+^` | `AltGr+Ä` `AltGr+$` | `AltGr+Ü` `AltGr+¨` | `AltGr+3` | `AltGr+2` | `$` |
| Turkish Q | `AltGr+-` | `AltGr+*` | `AltGr+Ü` | `AltGr+,` | `AltGr+7` `AltGr+0` | `AltGr+8` `AltGr+9` | `AltGr+3` | `AltGr+Q` | `AltGr+4` |
| UK | `Shift+\` | `\` | `Shift+#` | `` ` `` | `Shift+[` `Shift+]` | `[` `]` | `#` | `Shift+'` | `Shift+4` |
| US, Polish | `Shift+\` | `\` | `` Shift+` `` | `` ` `` | `Shift+[` `Shift+]` | `[` `]` | `Shift+3` | `Shift+2` | `Shift+4` |

- **`<` and `>`** are on one key left of Y or Z, the second with Shift. On the UK, US, Polish and Brazilian keyboards they are `Shift+,` and
  `Shift+.`, on the Czech one `AltGr+,` and `AltGr+.`, on the Hungarian one `AltGr+M` and `AltGr+.`.
- **US International**, common in the Netherlands, has everything where the US keyboard has it. But `~`, `` ` ``, `^`, `"` and `'` wait for the
  [next key](#nothing-appears).
- **No AltGr key, or it doesn't work?** On Windows, Ctrl and Alt together do the same.

### Italian on Windows

The Italian keyboard of Windows has no `~` and no `` ` `` at all. Hold Alt, type 126 on the number pad for `~`, or 96 for `` ` ``, and let go. Without a
number pad, [do without them](#do-without-the-key). Or add the US keyboard in the settings of Windows, and switch with the Windows key and
the space bar.

## Mac

On a Mac, most of these characters aren't printed on the keys.

| Keyboard | `\|` | `\` | `~` | `` ` `` | `{` `}` | `[` `]` | `#` | `@` |
|---|---|---|---|---|---|---|---|---|
| French | `Option+Shift+L` | `Option+Shift+:` | `Option+N` | `` ` `` | `Option+5` `Option+)` | `Option+Shift+5` `Option+Shift+)` | `Shift+@` | `@` |
| German | `Option+7` | `Option+Shift+7` | `Option+N` | `Shift+´` | `Option+8` `Option+9` | `Option+5` `Option+6` | `#` | `Option+L` |
| Italian | `Shift+\` | `\` | `Option+5` | `Option+9` | `Option+Shift+È` `Option+Shift++` | `Option+È` `Option++` | `Option+À` | `Option+Ò` |
| Norwegian, Swedish, Finnish | `Option+7` | `Option+Shift+7` | `Option+¨` | left of Backspace | `Option+Shift+8` `Option+Shift+9` | `Option+8` `Option+9` | `Shift+3` | `Option+2` |
| Spanish | `Option+1` | `Option+º` | `Option+Ñ` | `` ` `` | `Option+´` `Option+Ç` | `` Option+` `` `Option++` | `Option+3` | `Option+2` |
| Swiss | `Option+7` | `Option+Shift+7` | `Option+N` | `Shift+^` | `Option+8` `Option+9` | `Option+5` `Option+6` | `Option+3` | `Option+G` |
| UK | `Shift+\` | `\` | `` Shift+` `` | `` ` `` | `Shift+[` `Shift+]` | `[` `]` | `Option+3` | `Shift+2` |

The Danish keyboard is like the Norwegian one, except for `|`. To find that, or the characters of any other keyboard, let the Mac [show you](#let-the-computer-show-you).

**Option+7 does something else?** Then the terminal uses Option for [shortcuts](/guides/keyboard-shortcuts/). In Terminal, the box is called "Use Option as Meta
key", in the settings under Profiles, Keyboard. iTerm2 can use the left Option key for shortcuts and the right one for characters.

## Nothing appears

On many keyboards, `~`, `` ` ``, `^` and `´` wait for a letter, because they are also accents: `~` and then `n` gives `ñ`. Press the space bar after
them, and you get the character alone. So for `~/photos`, press `~`, the space bar, then the slash.

## Let the computer show you

- **Mac:** in the System Settings, under Keyboard, switch on the input menu in the menu bar. It has an entry Show Keyboard Viewer. Hold Option, or
  Option and Shift, and the picture shows what each key types.
- **Windows:** press the Windows key, Ctrl and O for the on-screen keyboard, and click on AltGr.
- **Linux with GNOME**, as on Ubuntu: in the settings, under Keyboard, the menu next to your layout has View Keyboard Layout.

## Do without the key

| Instead of | You can write |
|---|---|
| `~/photos` | `"$HOME/photos"` |
| `cd ~` | `cd` |
| `` `date` `` | `$(date)`, which is [better](/syntax/command-substitution/) anyway |
| any of them | copy it from this page |

A character like `“` or `’` from a text program isn't the same as `"` or `'`. Bash doesn't know [those as quotes](/syntax/quoting/).

## Change the layout

Many people who program switch to a US layout, because most of these characters are easy to reach there. On your own computer, add it in
the settings. For a machine without a desktop:

```sh
sudo dpkg-reconfigure keyboard-configuration     # Debian, Ubuntu: asks a few questions
sudo localectl set-keymap de                     # Fedora, Red Hat, Arch
sudo loadkeys de                                 # only until the next restart
setxkbmap de                                     # a desktop with X11, only until you log out
```

Over SSH, the layout of the server doesn't matter: your own computer turns the keys into characters. It does matter if you sit in front
of the server, or use the window that a hosting company offers for emergencies. There it's often a US layout, and a password with special
characters is suddenly "wrong". To check it, first type the password after `login:`, without pressing Enter: there you can see
which characters arrive. Then delete it, and log in as usual.
