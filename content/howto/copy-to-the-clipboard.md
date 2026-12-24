---
title: How do I copy a command's output to the clipboard?
description: "Send output to the clipboard with pbcopy, wl-copy, xclip or clip.exe, paste it back, and copy from a server over SSH."
category: Programs and the machine
keywords: [clipboard from terminal, pbcopy linux, xclip, xsel, wl-copy, clip.exe, copy file contents, paste in terminal, copy from ssh, osc 52]
related: [syntax/pipe, guides/keyboard-shortcuts, commands/base64, howto/set-a-variable-for-good, commands/tmux, howto/open-a-file-from-the-terminal]
exercises: []
---

The program depends on the system. Put it at the end of a pipe:

```sh
df -h | pbcopy                          # macOS
df -h | wl-copy                         # Linux with Wayland
df -h | xclip -selection clipboard      # Linux with X11
df -h | clip.exe                        # Linux in Windows (WSL)
```

For a file, write `pbcopy < notes.txt`.

`pbcopy` and `clip.exe` are there already. The packages for the others are called `wl-clipboard` and `xclip`.
`echo "$XDG_SESSION_TYPE"` tells you whether a Linux desktop uses `wayland` or `x11`. This practice machine has no desktop
and so no clipboard.

## Paste

| System | Print the clipboard |
|---|---|
| macOS | `pbpaste` |
| Wayland | `wl-paste` |
| X11 | `xclip -selection clipboard -o` |
| WSL | `powershell.exe Get-Clipboard \| tr -d '\r'` |

So `pbpaste | sort | pbcopy` sorts the lines you have copied.

## The same name everywhere

If you work on several systems, let a function in `~/.bashrc` choose:

```sh
clip() {
  if   command -v pbcopy   > /dev/null; then pbcopy
  elif command -v clip.exe > /dev/null; then clip.exe
  elif [[ -n ${WAYLAND_DISPLAY:-} ]];   then wl-copy
  else xclip -selection clipboard
  fi
}
```

Then it's always `df -h | clip`.

## From a server over SSH

`xclip` on the server knows nothing about the clipboard of your computer. But many terminals (iTerm2, Windows Terminal,
kitty, WezTerm, Alacritty) accept text for the clipboard as a special sequence, called OSC 52:

```sh
printf '\e]52;c;%s\a' "$(base64 -w 0 < notes.txt)"
```

It's meant for short texts. Some terminals ignore it, or want it allowed in their settings first. Inside `tmux`, type
`tmux set -g set-clipboard on` before.

The way that always works: run the command from your own computer, `ssh web01 cat notes.txt | pbcopy`.

## Usual mistakes

- **`Error: Can't open display`** from `xclip`: there's no desktop, for example over SSH or in cron.
- **`xclip` without `-selection clipboard`** copies to the other clipboard of X11, the one you paste with the middle mouse
  button.
- **A line break too many.** `echo` adds one. For a password or a token, write `printf '%s' "$token" | pbcopy`.
- **`Ã©` instead of `é`** after `clip.exe`: it doesn't expect UTF-8. Convert the text first:
  `iconv -f UTF-8 -t UTF-16LE notes.txt | clip.exe`.
- **Only the normal output is copied.** For error messages too, write `./build.sh 2>&1 | pbcopy`.
