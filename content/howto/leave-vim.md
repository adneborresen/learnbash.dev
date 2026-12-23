---
title: How do I get out of Vim?
description: "Press Esc, type :q! and press Enter. How to save before you leave, what the modes are, and what to do when Vim still doesn't let you go."
category: Programs and the machine
keywords: [exit vim, quit vim, close vim, save and quit, leave vi, stuck in vim, ":wq", ":q!", "E37: No write since last change", recording @]
related: [commands/vi, commands/nano, howto/write-a-file-with-sudo, commands/jobs, howto/change-the-default-editor]
exercises: [get-me-out, write-something, fix-the-config]
---

**Press Esc, type `:q!` and press Enter.** That leaves Vim and throws your changes away. To keep them, type `:wq`
instead.

| After Esc, type | It |
|---|---|
| `:q!` and Enter | leaves without saving |
| `:wq` and Enter | saves and leaves |
| `:q` and Enter | leaves if nothing was changed |
| `ZZ` or `ZQ` | saves and leaves, or leaves without saving; no `:` and no Enter |

It's the same in `vi`, also in the small one of this practice machine.

## Why Esc comes first

In Vim, the same keys do different things, depending on the mode:

- **Normal mode**, where Vim starts: keys are commands. `x` deletes a character, `dd` a whole line.
- **Insert mode**, after `i` and some other keys: keys write text. Vim shows `-- INSERT --` at the bottom.
- **Command line**, after `:`: what you type appears at the bottom and is carried out with Enter.

Esc leads back to normal mode from everywhere. If you're there already, it does no harm.

If `git commit` opened Vim, it wants a message for the commit. `i`, your text, Esc and `:wq` make the commit. If you leave
with `:q!` before writing anything, Git makes none.

## It still doesn't leave

Look at the bottom line of the screen:

| You see | It means | Do this |
|---|---|---|
| `E37: No write since last change` | the file was changed | `:wq` to save, `:q!` to drop it |
| `:q!` in the middle of your text | you were in insert mode | delete it with Backspace, press Esc, type it again |
| `recording @a` | you pressed `q` and a letter, and Vim records your keys | `q` ends the recording; you can also just leave |
| `[Command Line]` | you typed `q:` instead of `:q` | `:q` and Enter closes this window; then once more |
| `E173: 1 more file to edit` | Vim was started with several files | `:qa!` |
| One window closes, others stay | the screen was split | `:qa!`, or `:wqa` to save them all |
| `E32: No file name` | there's no file to save to yet | `:wq notes.txt` |
| No reaction to any key | Ctrl+S stopped the output, in versions before 2020 | press Ctrl+Q |

If Vim disappears and the shell says `Stopped`, you pressed Ctrl+Z. It's only paused. `fg` brings it back, and then you
can leave properly.

The small `vi` on this machine has no recording and no `:qa`, and says some of it in other words:
`No write since last change (:q! overrides)`.

## You aren't allowed to save

`E45: 'readonly' option is set` or `E212: Can't open file for writing` mostly means that the file belongs to somebody
else, often root. (`E212` also appears if the folder doesn't exist.) Save your work under another name, then leave:

```sh
:w /tmp/shop.conf
:q!
```

Back in the shell, `sudo cp /tmp/shop.conf /etc/shop.conf` puts it in place. Next time, start with
`sudo vi /etc/shop.conf`. For a shortcut within Vim, see
[How do I write to a file that needs sudo?](/howto/write-a-file-with-sudo/)

## So that it doesn't happen again

`git commit`, `crontab -e` and others open the editor in the variable `EDITOR`. If there's none, the system chooses: `nano` on Ubuntu, often Vim
elsewhere. If you prefer `nano`, put this into `~/.bashrc`:

```sh
export EDITOR=nano
```
