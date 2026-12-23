---
id: fix-the-config
title: "Review: fix the config"
module: vi
concept: "Review: editing a file on a server"
introduces: []
reuses: [":wq", ":q!", dd, ":%s", sudo, cat]
check: state
show_solution: false
---

## Story

The shop's database has moved to another machine, from `db1` to `db2`, and this morning the shop can't find it any
more. Where to look for it is written in `/etc/shop/shop.conf` on the web server. Minh has sent you a list of
what has to change there, and of two older mistakes to correct on the same occasion.

As before, there is only `vi` on the web server. The file belongs to `root`, and you may use `sudo`.

## Goal

Make these four corrections in `/etc/shop/shop.conf`:

- The name `db1.internal` becomes `db2.internal` wherever it is used.
- The line `debug = on` is removed.
- In the section `[database]`, `timeout = 300` has a zero too many. It should be `timeout = 30`.
- A new line comes at the very top, above all others:

  ```
  # 2027-02-08 Minh: the database is on db2 now
  ```

All other settings stay exactly as they are. The file still belongs to `root`, and nobody else can change it.

## Hint 1

Four corrections of four kinds: a name in many places, a line too many, a digit too many, and a line that is
missing. Take one after the other, and look at the result before you go on. None of them has to be right at the
first try: as long as nothing is saved, everything can be taken back.

## Hint 2

You may read the file, but only `root` may write to it. The editor says so in the bottom line as soon as the file is
open. It's better to notice that before the first correction than after the last.

## Hint 3

Some lines look almost like the ones on the list. Another server has nearly the same name, a second setting is about
`debug`, and 300 isn't only a timeout. All of these stay.

Before you save, go through the file once more. The new note is the first line, and the old name of the server isn't
found any more.

## Explanation

You have used nearly everything you need from `vi` on a server:

| To | You press |
|---|---|
| find a place | `/word`, `n`, `gg`, `G` |
| write | `i`, then the text, then <kbd>Esc</kbd> |
| delete | `x`, `dd` |
| replace everywhere | `:%s/old/new/g` |
| take back | `u` |
| save and leave, or leave without saving | `:wq`, `:q!` |

If `vi` confuses you, press <kbd>Esc</kbd>, then `:q!`, and start again with a clear head. That is quicker than
repairing.

**When the file belongs to root**, start the editor with `sudo vi FILE`. Without it, `vi` opens the file all the same
and lets you change it on the screen, but refuses to save: `'/etc/shop/shop.conf' is read only`. Vim says
`'readonly' option is set`. Your work isn't lost then. Save it in a place of your own with `:w /tmp/shop.conf`, leave with
`:q!`, and put it back with `sudo cp /tmp/shop.conf /etc/shop/shop.conf`. Making the file writable for everybody would be
quicker, but then it stays like that, and the next person who changes it may not be a colleague.

**Settings are fragile.** One wrong letter in them can stop a whole service. Three habits help:

- **Keep a copy** before you begin: `sudo cp shop.conf shop.conf.bak`.
- **Compare** when you are finished: `diff shop.conf.bak shop.conf` shows what you have changed, and nothing else should
  be there.
- **Test**, if the program can do that. `nginx -t` and `sshd -t` read their settings and report mistakes, without
  touching the service that is running.

Most programs read their settings only when they start. So after a change they have to be restarted, or told to read
them again.

If you begin to like `vi`: on a computer with Vim, `vimtutor` is a lesson of half an hour that you do inside the
editor.
