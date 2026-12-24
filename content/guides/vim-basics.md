---
title: "Vim basics: enough to get work done"
description: "Edit a settings file in vi or Vim: modes, moving, changing with a verb and a motion, search and replace, saving, and five lines for your ~/.vimrc."
category: Work on servers
keywords: [vim tutorial, learn vim, vi editor basics, vim cheat sheet, vimrc, vim modes, vim search and replace, vim commands for beginners, nano or vim, vimtutor, neovim, vim copy paste, copy and paste in vim]
related: [commands/vi, howto/leave-vim, commands/nano, guides/first-hour-on-a-server, howto/write-a-file-with-sudo]
exercises: [get-me-out, write-something, move-and-delete, find-and-replace, fix-the-config]
---

You're on a server, a settings file needs one other number, and the only editor there is `vi`. This guide gets you
through that, and then shows the one idea that makes people stay with Vim.

If you're stuck in it right now: Esc, then `:q!` and Enter.

## Do I have to learn it?

No. [`nano`](/commands/nano/) is on most servers, shows its keys at the bottom of the screen, and does the same job
on a settings file. If you edit something once a week, use it, and put `export EDITOR=nano` into your
`~/.bashrc`, so that `crontab -e` and `git commit` open it too.

You need `vi` where nothing else is installed: in small containers, on routers, on old machines. And you may
want Vim if you edit files on servers all day.

`vi` is the old name, and what starts depends on the system: mostly Vim, or a small relative. Here it's the one from
BusyBox:

```run
vi --help 2>&1 | head -n 1
```

```output
BusyBox v1.… multi-call binary.
```

The keys in this guide work in both. Where something needs Vim, it says so.

## A file to practise with

```run
cat > shop.conf <<'END'
# shop settings
port = 80
name = "lamp shop"
mode = test
colour = blue
mail = ada@shop.test
timeout = 300
END
cp shop.conf shop.conf.bak
```

Press Run, then type `vi shop.conf` in that terminal and try each step as you read. If the file is a mess, leave with
`:q!` and open it again.

## Two modes

| Mode | Keys | How you get there |
|---|---|---|
| Normal | are commands | Esc |
| Insert | write text | `i`, `a`, `o` and others |

You start in normal mode, because most of the work on a file isn't writing: it's going somewhere and changing
something. So you go into insert mode for a few words and leave it again with Esc. If you're not sure where you are,
press Esc.

The three ways in that you'll use most:

- `i` writes at the cursor.
- `A` writes at the end of the line, wherever the cursor is.
- `o` opens a new line below.

Try it: `A`, a space, `# old`, Esc. Then press `u`, which undoes the last change. `u` is your safety net. In Vim, Ctrl+R
brings back what `u` took away; the `vi` here can't do that.

## Move without the arrow keys

The arrow keys work. These are quicker over longer ways:

| To | Press |
|---|---|
| the first, the last line | `gg`, `G` |
| line 5 | `:5` and Enter, or `5G` |
| the start, the end of the line | `0`, `$` |
| the next word, back one | `w`, `b` |
| the next `=` in this line | `f=` |
| the next `mode`, wherever it is | `/mode` and Enter, then `n` for the one after |

Searching is the one to get used to. In a file of 400 lines you never scroll to a setting. You type `/timeout`.

## A verb and a motion

This is the idea behind it all. `d` deletes, `c` changes, `y` copies ("yank"). None of them does anything on its own:
it waits for a motion, and works from the cursor to where that motion would go.

| Keys | Do |
|---|---|
| `dw` | delete to the next word |
| `d$` | delete to the end of the line |
| `dG` | delete from this line to the end of the file |
| `d/mail` and Enter | delete up to the word `mail` |
| `cw` | replace a word: deletes it and starts insert mode |
| `ct"` | replace everything up to the next `"` |
| `y$` | copy to the end of the line |

The verb twice means the whole line: `dd`, `cc`, `yy`. A number repeats: `3dd` deletes three lines. `p` puts back what
you last deleted or copied. And `.` repeats the last change, whatever it was.

So you learn three verbs and ten motions, and can already say thirty things. That's why people who know Vim seem so
quick.

Vim has another kind of motion, which works from the middle of a word or a text. These are **Vim only**, and they're
the ones you'll miss elsewhere:

| Keys | Do |
|---|---|
| `ciw` | change the word the cursor is in |
| `ci"` | change the text between the quotes |
| `dap` | delete the paragraph |

## Jobs you'll really have

**Change a value.** Go to it by searching, then replace the word:

`/port` Enter, `w` `w`, `cw`, `8080`, Esc

**Comment out two lines.** Write the `#` once, then go down and repeat it with the dot:

`/mail` Enter, `I`, `#` and a space, Esc, `j`, `.`

**Move a line down.** `dd` cuts it, `p` puts it below the line you're on now: `dd` `p`. To copy it instead: `yy` `p`.

**Replace a word everywhere.** `%` means all lines, the `g` every match in a line:

```
:%s/shop/store/g
```

Search with `/shop` first, to see what else has that word: here, the address in `mail` would change too. In Vim,
`:%s/shop/store/gc` asks at every match. The `vi` on this machine ignores the `c` and **replaces all of them without
asking**. `u` undoes the whole replacement in both.

**Indent a block.** `>>` moves a line to the right, `<<` to the left, `3>>` moves three lines.

**Paste text from the web.** In Vim, type `:set paste` before and `:set nopaste` after it, if every line ends up further
to the right than the last.

## Save, and look at what you did

`:w` saves, `:q` leaves, `:wq` does both. `:q!` leaves without saving. Then compare with your copy:

```sh
diff shop.conf.bak shop.conf
```

```
2c2
< port = 80
---
> port = 8080
```

Only what you wanted to change should be there. For a file that belongs to root, start with `sudo vi FILE`; Vim warns you
at the bottom of the screen with `[readonly]` if you forgot. Then you can still
[save it](/howto/write-a-file-with-sudo/).

## Five lines for your `~/.vimrc`

Vim reads its settings from this file. At first it doesn't exist: create it with `vim ~/.vimrc`. These lines are worth
having on every machine:

```sh
syntax on
set number
set hlsearch incsearch
set ignorecase smartcase
set expandtab shiftwidth=4 tabstop=4
```

| Line | Effect |
|---|---|
| `syntax on` | colours, so that a missing quote shows at once |
| `set number` | line numbers, for `line 14: syntax error` |
| `set hlsearch incsearch` | marks all matches, and jumps to the first while you type. `:noh` removes the marks |
| `set ignorecase smartcase` | `/error` finds `Error` too; `/Error` only that |
| `set expandtab shiftwidth=4 tabstop=4` | Tab writes four spaces |

Without a `~/.vimrc`, newer Vims load a set of defaults, in which the mouse belongs to Vim, so that you can't select
text for copying as usual. With one, the mouse belongs to your terminal again.

Try a setting first by typing it with a colon: `:set number`. The `vi` here answers `bad option: number`. It knows only
a few, among them `autoindent`, `expandtab` and `tabstop`, and reads them from `~/.exrc`.

## How to go on

- Part 15 of the [course](/#part-15) lets you practise all of this in five exercises, beginning with
  [the way out](/challenges/get-me-out/). The [page about `vi`](/commands/vi/) lists the keys.
- `vimtutor` is a lesson of half an hour that comes with Vim. You edit the text of the lesson itself.
- `:help cw` explains `cw`, and `:q` closes the help.
- Add one new key a week, not twenty in a day. Start with the thing that annoyed you: if you pressed `x` eleven times,
  look up what would have done it in two.
- The keys aren't lost on you elsewhere. `less` and `man` search with `/` and `n` too, and most large editors have a Vim
  mode.

## Usual mistakes

- **Caps Lock is on.** Then every key is another command. `J` joins lines, `U` undoes things. Switch it off, then press
  `u` until the text is right.
- **The screen is frozen.** You pressed Ctrl+S. Ctrl+Q wakes it up.
- **Vim is gone and there's a prompt.** You pressed Ctrl+Z. `fg` brings it back.
- **Arrow keys write letters such as `A` and `B`.** That's an old or very small `vi` in insert mode. Press Esc before you
  move.
- **No colours, no `:help`, no `ciw`.** On Debian and Ubuntu, sometimes only a reduced Vim is installed.
  `sudo apt install vim` gets the complete one.
- **Editing the running configuration without a copy.** `cp file file.bak` takes three seconds.
