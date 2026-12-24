---
title: How do I change a setting in a file from a script?
description: Set a value in a configuration file with sed, whatever it was before, and add the line if it isn't there.
category: Files and folders
keywords: [edit config file, change value in config, sed replace value, update configuration, set key value, uncomment line, change port in config]
related: [commands/sed, howto/add-a-line-once, howto/variable-in-sed-or-awk, howto/read-a-settings-file, commands/diff, howto/fill-in-a-template]
exercises: [edit-the-file-itself, merge-configs, lost-changes]
setup: |
  cat > shop.conf <<'EOF'
  # The port of the shop
  port = 8080
  support = help@shop.example
  #timeout = 60

  [mail]
  port = 25
  EOF
---

```sh
sed -i.bak 's/^port = .*/port = 9090/' shop.conf
```

This replaces every line that begins with `port = `, whatever the old value was. `^` is the beginning of the line, `.*`
the rest of it. The original stays as `shop.conf.bak`.

First look which lines it would change. Without `-i`, and compared with the file:

```run
sed 's/^port = .*/port = 9090/' shop.conf | diff shop.conf -
```

```output
2c2
< port = 8080
---
> port = 9090
7c7
< port = 25
---
> port = 9090
```

It would change two lines. The second one belongs to the section `[mail]`, so it must stay.

## Only in one section

In front of `s` you can say where. From the first line to the first `[`:

```run
sed -i.bak '1,/^\[/s/^port = .*/port = 9090/' shop.conf
diff shop.conf.bak shop.conf
```

```output
2c2
< port = 8080
---
> port = 9090
```

For the section `[mail]` it's from that line to the next `[`: `sed '/^\[mail\]/,/^\[/s/^port = .*/port = 587/'`.

## The line is switched off with a #

`#*` stands for any number of `#`, also none, and ` *` for spaces:

```run
sed -i 's/^#* *timeout = .*/timeout = 30/' shop.conf
grep -n timeout shop.conf
```

```output
4:timeout = 30
```

## Add the setting if it's missing

`sed` changes nothing and says nothing when no line matches. A function for simple files without sections looks first:

```run
set_value() {
  if grep -q "^$2 = " "$1"; then
    sed -i "s|^$2 = .*|$2 = $3|" "$1"
  else
    printf '%s = %s\n' "$2" "$3" >> "$1"
  fi
}
printf 'port = 8080\n' > stock.conf
set_value stock.conf port 9090
set_value stock.conf photos /srv/photos
cat stock.conf
```

```output
port = 9090
photos = /srv/photos
```

The value may contain slashes, because `|` is the separator here. It mustn't contain `|`, `&` or a backslash:
[How do I use a variable in sed or awk?](/howto/variable-in-sed-or-awk/)

## Usual mistakes

- **Without the `^`**, `s/port = .*/…/` also changes the end of `support = …`.
- **Nothing happened.** The line may be `port=8080`, without spaces. `s/^port *=.*/port = 9090/` finds both.
- **A file in `/etc`** needs `sudo sed -i.bak …`. That works, because `sed` opens the file itself.
- **The file is a link**, as often in `/etc/nginx/sites-enabled`. `sed -i` puts a real file in its place. Use the path
  of the real file, or add `--follow-symlinks`.
- **The program still uses the old value.** Most read their settings only when they start. Many can check the file
  first, such as `nginx -t` or `sudo sshd -t`. Then restart the service.
- **JSON and YAML** aren't made of independent lines. For JSON, use [jq](/commands/jq/).
