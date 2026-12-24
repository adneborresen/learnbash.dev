---
title: How do I write to a file that needs sudo?
description: "Why sudo echo > file says Permission denied, and what works instead: sudo tee for one line or many, sudo install for a finished file."
category: Files and folders
keywords: [sudo echo permission denied, sudo redirect, sudo tee, append to /etc/hosts, write to protected file, edit file as root, "sudo >>"]
related: [commands/tee, commands/sudo, errors/permission-denied, syntax/redirect-output, howto/add-a-line-once]
exercises: [borrowed-powers, watch-and-keep]
setup: |
  allow_sudo
  printf 'port = 8080\n' > /etc/shop.conf
  printf 'port = 9090\nphotos = /srv/photos\n' > shop.conf
---

```sh
echo '10.0.0.7 db01' | sudo tee -a /etc/hosts > /dev/null
```

`tee` writes what comes through the pipe to a file. Here it runs with `sudo`, so it may. `-a` adds to the end; **without
`-a`, the old contents are gone**. `tee` also shows the text on the screen, and `> /dev/null` hides that.

```run
echo '10.0.0.7 db01' | sudo tee -a /etc/hosts > /dev/null
tail -n 1 /etc/hosts
```

```output
10.0.0.7 db01
```

## Why not sudo echo?

```run
sudo echo 'timeout = 30' >> /etc/shop.conf
```

```output
-bash: /etc/shop.conf: Permission denied
```

Your own shell opens the file for `>>`, before `sudo` starts. Only `echo` runs with `sudo`, and it doesn't need it.

## Many lines

The same with a here-document. This replaces the file, so look at the old one first or keep a copy:

```run
sudo cp /etc/shop.conf /etc/shop.conf.bak
sudo tee /etc/shop.conf > /dev/null <<'END'
port = 8080
timeout = 30
END
diff /etc/shop.conf.bak /etc/shop.conf
```

```output
1a2
> timeout = 30
```

## Change one value

`sed -i` opens the file itself, so `sudo` in front is enough:

```run
sudo sed -i 's/^port = .*/port = 8081/' /etc/shop.conf
cat /etc/shop.conf
```

```output
port = 8081
timeout = 30
```

## A finished file

Write it as yourself, in your own folder. `install` copies it and sets the permissions at the same time. The copy
belongs to root:

```run
sudo install -m 644 shop.conf /etc/shop.conf
ls -l /etc/shop.conf
```

```output
-rw-r--r-- 1 root root … /etc/shop.conf
```

For passwords and keys, use `-m 600`: then only root can read the file.

## By hand

`sudoedit /etc/shop.conf` opens a copy in your editor and puts it back when you're done. If you've already changed the
file in Vim and it can't be saved, type `:w !sudo tee % > /dev/null`.

## Usual mistakes

- **`sudo cat > /etc/shop.conf`** and `sudo cat shop.conf >> …` fail for the same reason as `echo`.
- **`sudo chmod 777 /etc/shop.conf`** makes the message go away, and lets every program change the file.
- **`sudo` for a file in your own folder.** It then belongs to root, and next time you need `sudo` again. Give it back
  with `sudo chown "$USER" FILE`.
