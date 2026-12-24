---
title: tree
description: Draws a folder and everything inside it as a tree.
category: Files and folders
keywords: [folder structure, directory tree, show subfolders, list recursively, folder diagram]
usage: tree [OPTION]... [DIRECTORY]...
options:
  - flags: ["-L"]
    arg: NUM
    text: Go only NUM levels deep.
  - flags: ["-d"]
    text: Show folders only.
  - flags: ["-a"]
    text: Show hidden entries too, those whose name starts with a dot.
  - flags: ["-I"]
    arg: PATTERN
    text: Leave out names that match the pattern; separate several patterns with |.
  - flags: ["-P"]
    arg: PATTERN
    text: Show only files that match the pattern. Folders are still shown.
  - flags: ["--prune"]
    text: Leave out empty folders, also those that are empty because of -P or -I.
  - flags: ["-h"]
    text: Show the size of each file with a unit, such as 48K.
  - flags: ["-s"]
    text: Show the size of each file in bytes.
  - flags: ["--du"]
    text: Show for each folder the size of everything inside it.
  - flags: ["-p"]
    text: Show the permissions of each file.
  - flags: ["-u"]
    text: Show the owner of each file.
  - flags: ["-g"]
    text: Show the group of each file.
  - flags: ["-D"]
    text: Show the date of the last change of each file.
  - flags: ["-F"]
    text: Mark the kind of each entry with a character, such as / for folders and * for programs.
  - flags: ["-f"]
    text: Show each name with its whole path.
  - flags: ["-i"]
    text: Don't draw the lines of the tree.
  - flags: ["-t"]
    text: Sort by date of the last change, oldest first.
  - flags: ["-r"]
    text: Turn the order around, so that names go from z to a, and with -t the newest comes first.
  - flags: ["--dirsfirst"]
    text: List folders before files.
  - flags: ["--gitignore"]
    text: Leave out the files that Git ignores according to .gitignore.
  - flags: ["--noreport"]
    text: Leave out the last line with the number of folders and files.
  - flags: ["--charset"]
    arg: NAME
    text: Draw the lines with characters from this set. With ascii, only plain characters are used.
  - flags: ["-C"]
    text: Always use colours, also when the output goes through a pipe or into a file.
  - flags: ["-J"]
    text: Print the tree as JSON.
  - flags: ["-o"]
    arg: FILE
    text: Write the tree to this file instead of the screen.
related: [commands/ls, commands/find, commands/du]
exercises: []
setup: |
  mkdir -p webshop/public/images webshop/public/css webshop/config webshop/node_modules/left-pad
  printf '<h1>Shop</h1>\n' > webshop/public/index.html
  printf 'h1 { color: navy }\n' > webshop/public/css/main.css
  head -c 48213 /dev/zero > webshop/public/images/desk-lamp.jpg
  printf 'port=80\n' > webshop/config/shop.conf
  printf 'KEY=example\n' > webshop/.env
  printf 'x\n' > webshop/node_modules/left-pad/index.js
---

## Show a folder's structure

```run
tree webshop
```

```output
webshop
├── config
│   └── shop.conf
├── node_modules
│   └── left-pad
│       └── index.js
└── public
    ├── css
    │   └── main.css
    ├── images
    │   └── desk-lamp.jpg
    └── index.html

7 directories, 5 files
```

Without a name, `tree` shows the current folder. The last line counts everything shown, the top
folder included.

## Keep it short

`-L 1` stops after one level, `-d` leaves out files, and `-I` leaves out names you don't want to see, here
the folder with installed packages:

```run
tree -L 1 webshop
tree -d -I node_modules webshop
```

```output
webshop
├── config
├── node_modules
└── public

4 directories, 0 files
webshop
├── config
└── public
    ├── css
    └── images

5 directories
```

Quote a pattern with special characters: `tree -I 'node_modules|*.log'`.

## Only some files

`-P` shows only matching files, and `--prune` leaves out folders without any:

```run
tree -P '*.css' --prune webshop
```

```output
webshop
└── public
    └── css
        └── main.css

3 directories, 1 file
```

## Hidden files and sizes

```run
tree -ah --dirsfirst -I node_modules webshop
```

```output
[ 120]  webshop
├── [  60]  config
│   └── [   8]  shop.conf
├── [ 100]  public
│   ├── [  60]  css
│   │   └── [  19]  main.css
│   ├── [  60]  images
│   │   └── [ 47K]  desk-lamp.jpg
│   └── [  14]  index.html
└── [  12]  .env

5 directories, 5 files
```

The size of a folder is not the size of what is in it. Add `--du` for that, or use `du -sh`.

## Copy it into a document

`--charset ascii` draws with plain characters, which survive in any e-mail or text file:

```run
tree --charset ascii --noreport webshop/public
```

```output
webshop/public
|-- css
|   `-- main.css
|-- images
|   `-- desk-lamp.jpg
`-- index.html
```

## Usual mistakes

- **`command not found`.** Many systems don't include `tree`. On Debian and Ubuntu, install it with
  `sudo apt install tree`. Without it, `find webshop` lists the same names, one path per line.
- **It prints for minutes.** The folder is large, as `/` or a home folder can be. Press Ctrl+C and add
  `-L 2`.
- **A file is missing from the tree.** Its name starts with a dot. Add `-a`.
