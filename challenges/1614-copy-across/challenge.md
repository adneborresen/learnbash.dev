---
id: copy-across
title: Copy across
module: servers
concept: "Copying files to and from a server"
introduces: [scp]
reuses: [ssh, cp, rsync, relative path]
check: state
other_ways:
  with-rsync: "rsync over SSH. It only sends what has changed, and it can show you beforehand what it would do."
---

## Story

The shop's website now lives on the server `web01`, under the user `shop`. You can log in there with
your key: `ssh shop@web01`.

Ikaika has taken pictures of the new lamps. They are here, in `~/pictures`, together with a new page,
`~/lamps.html`. Both belong on the server. On the way back you can bring something along: Wilhelmina
needs the list of last month's visitors, and that one is only on `web01`.

Until now, Ikaika mailed such files to himself. That works up to 25 MB.

## Goal

At the end, there are copies in these places. On the server, everything is in the home folder of `shop`:

| From | To |
|---|---|
| `~/lamps.html` here | the folder `www` on `web01` |
| the whole folder `~/pictures` here | the folder `www` on `web01`, so that it has `www/pictures/lamp-1.jpg` and so on |
| `reports/visitors.csv` on `web01` | your home folder here, `~/visitors.csv` |

On the server there is a folder `www/pictures` already, with a picture of mugs in it. It stays. So do
the originals.

## Hint 1

You know a command that copies files from one folder to another: first what, then where to. There is a
relative of it for two machines. The only new thing is how you say "on that server" when you name a
file.

## Hint 2

The command is `scp`. In front of a path on the server you write the user, the server and a **colon**:
`shop@web01:www/`. What comes after the colon starts in the home folder there. For a folder, `scp` needs
the option `-r`, like `cp`.

You can look at the result without leaving: `ssh shop@web01 ls www www/pictures`.

## Hint 3

```sh
scp ~/lamps.html shop@web01:www/
scp -r ~/pictures shop@web01:www/
```

The third one goes the other way round: first `shop@web01:reports/visitors.csv`, then `~/`.

## Explanation

**`scp`** is `cp` through an SSH connection. It logs in like `ssh`, with the same key, and everything is
encrypted on the way.

| You write | It means |
|---|---|
| `lamps.html` | a file here |
| `shop@web01:lamps.html` | a file in the home folder of `shop` on `web01` |
| `shop@web01:/var/log/web.log` | a file with an absolute path on `web01` |
| `shop@web01:` | the home folder of `shop` itself |

**The colon** decides. Without it, the name is an ordinary file name:

```sh
scp lamps.html shop@web01
```

This prints no error. It makes a copy of the page here, in the current folder, in a file called
`shop@web01`. If something "was copied" but isn't on the server, look for such a file with `ls`.

Four more things to know:

- For a folder, name the place that should contain it: `www/`. With `shop@web01:www/pictures`, everything
  would end up in `www/pictures/pictures`, because there is a folder of that name already. `cp -r` does
  the same.
- `scp` replaces files on the other side without asking, just as `cp` does.
- You can only write where the user on the server may write. For a folder like `/etc`, copy the file to
  the home folder first, log in and move it with `sudo`.
- Put a pattern for files on the server in quotes, so that it is expanded over there:
  `scp 'shop@web01:reports/*.csv' .`

**For more than a few files, `rsync` is better.** You know it from copying folders. It takes the same
names with a colon:

```sh
rsync -av ~/pictures/ shop@web01:www/pictures/
```

`scp` sends everything, every time. `rsync` compares first and sends only what is different, so the
second run takes a moment instead of an hour. After a broken connection, it goes on with the files that
are missing. And `-n` shows what would happen. It has to be installed on both machines. The slash at the
end of `pictures/` still means "what is in it".
