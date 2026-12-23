---
title: How do I open a file or a folder with its program from the terminal?
description: "xdg-open on Linux, open on a Mac and explorer.exe in WSL open files, folders and web pages as a double-click does. One function for all, and how to set the program."
category: Files and folders
keywords: [xdg-open, open file from command line, open folder from terminal, open file manager from terminal, explorer.exe wsl, wslview, open pdf from terminal, open browser from terminal, set default application linux, xdg-mime default, open terminal here, mac open command]
related: [howto/copy-to-the-clipboard, guides/open-a-terminal, guides/linux-and-macos, howto/keep-running-after-logout, commands/scp, commands/file, syntax/dev-null, howto/list-files-with-full-paths]
exercises: []
---

| System | A file | This folder | A web page |
|---|---|---|---|
| Linux | `xdg-open bill.pdf` | `xdg-open .` | `xdg-open https://example.com` |
| Mac | `open bill.pdf` | `open .` | `open https://example.com` |
| Windows, in WSL | `explorer.exe bill.pdf` | `explorer.exe .` | `explorer.exe https://example.com` |

It's the same as a double-click: the system looks up which program belongs to this kind of file. The dot is the folder you're in.

(This practice machine has no desktop. We tried the commands for Linux on Ubuntu 24.04 and 26.04, with a virtual screen instead of
a complete desktop. The parts about Mac and Windows are from documentation.)

- **Linux:** `xdg-open` takes one file at a time. On Ubuntu, `open` is a second name for it.
- **Mac:** `open -a Preview photo.jpg` takes a certain program, and `open -R bill.pdf` shows the file in the Finder without opening it.
- **WSL**, the Linux inside Windows: `explorer.exe` wants a path as Windows writes it, unless the file is in the folder you're in.
  `wslpath` translates: `explorer.exe "$(wslpath -w ~/bills/march.pdf)"`. Older guides use `wslview` from the
  package `wslu`, which Ubuntu 26.04 no longer has. A web address with a `=` in it can open your documents instead. Click on the address
  with Ctrl then: Windows Terminal opens it.

## One function for all of them

Put this into your [`~/.bashrc`](/guides/startup-files/). Then `o bill.pdf` opens a file on every system, and `o` alone the current
folder. (It isn't for web addresses.)

```sh
o() {
  local file=${1:-.}
  if [[ ! -e $file ]]; then
    echo "o: there is no $file" >&2
    return 1
  fi
  if [[ $OSTYPE == darwin* ]]; then
    open "$file"
  elif command -v wslpath > /dev/null; then
    explorer.exe "$(wslpath -w "$file")"
  else
    (xdg-open "$file" > /dev/null 2>&1 &)
  fi
}
```

The line with `xdg-open` does more than the others, because on Linux the window often belongs to your terminal:

- **The terminal is blocked** until you close the window. `&` starts the program in the background, and the brackets keep Bash from
  printing a job number.
- **The window closes together with the terminal**, also after a plain `xdg-open notes.txt &`, and what you haven't saved is lost. The
  brackets prevent this too.
- **The program writes messages into your terminal**, warnings that nobody needs. `> /dev/null 2>&1` throws them away, also the
  useful ones. That's why the function looks first whether the file exists.

## It opens in the wrong program

On Linux, ask what kind of file it is, and which program is set for that kind. Then set another one:

```
$ xdg-mime query filetype photos/lamp.jpg
image/jpeg
$ xdg-mime query default image/jpeg
display-im7.q16.desktop
$ xdg-mime default feh.desktop image/jpeg
$ xdg-mime query default image/jpeg
feh.desktop
```

The programs are called by the names of their `.desktop` files. You find them in `/usr/share/applications` and
`~/.local/share/applications`: `ls /usr/share/applications | grep -i firefox`. Your choice is stored in `~/.config/mimeapps.list`.
A folder is of the kind `inode/directory`.

A mistyped name isn't noticed. `xdg-mime default` says nothing, your old choice is gone, and the system takes any other program that fits.
So ask again afterwards, as above.

On a Mac, choose "Get Info" for the file in the Finder, then "Open with" and "Change All". In Windows, it's "Open with" in the menu of
the right mouse button.

## The other way round

- **The path of a file:** drag the file from the file manager into the terminal. Its full path appears where the cursor is. For a
  folder, type `cd` and a space first, then drag it there and press Enter.
- **A terminal in this folder:** on many Linux desktops, right-click on an empty place in the file manager and choose "Open in
  Terminal". On a Mac, right-click the folder and look under "Services" for "New Terminal at Folder". If it's missing, switch it on in
  the system settings: Keyboard, Keyboard Shortcuts, Services. In Windows 11, right-click in the folder and choose "Open in Terminal".
  If that's PowerShell, type `wsl`: Linux starts in the same folder.

## On a server

Over [SSH](/commands/ssh/), the command runs on the server, and there's no screen:

```
$ xdg-open files/bill.pdf
…
xdg-open: no method available for opening 'files/bill.pdf'
```

Copy the file, and open it on your computer. (`scp` replaces a `bill.pdf` that is there already, without asking.)

```sh
scp web01:files/bill.pdf .
xdg-open bill.pdf
```

For many files, [mount the folder with `sshfs`](/guides/share-folders/#only-for-you-sshfs). `ssh -X web01` can show the window of
a program from the server on your screen, but it's slow, and the program has to be installed there.

## Usual mistakes

- **`xdg-open: file 'gone.pdf' does not exist`**: the name is mistyped, or you're in another folder. Look with `ls`.
- **`xdg-open: unexpected argument`**: only one file at a time. For several, write `for f in *.jpg; do o "$f"; done`, and count
  them first, because each may open a window.
- **`xdg-open: command not found`**: install the package `xdg-utils`.
- **It opens a script in an editor, and you wanted to run it.** Write [`./backup.sh`](/howto/run-a-script-from-anywhere/).
- **Files from strangers.** Opening them this way is as risky as a double-click. [`file`](/commands/file/) shows what a file
  really is, without opening it.
