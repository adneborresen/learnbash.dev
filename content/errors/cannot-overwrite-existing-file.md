---
title: "cannot overwrite existing file"
description: "The option noclobber is on, so > refuses to replace a file. Write >| to do it once, or switch the option off."
category: Scripts
keywords: ["bash: cannot overwrite existing file", noclobber, "set -C", "zsh: file exists", "cannot create: File exists", "set -o noclobber", "force overwrite redirect", "turn off noclobber"]
related: [syntax/redirect-output, commands/set, errors/file-exists, syntax/shopt, commands/mktemp]
exercises: [leave-a-note, one-at-a-time]
setup: |
  printf '#!/bin/bash\necho "42 orders" > report.txt\n' > nightly.sh
  printf 'lamp 4\nchair 9\n' > stock.txt
---

## What it means

Normally `>` empties a file that exists and writes the new contents. With the option `noclobber`, Bash refuses that
and leaves the file as it is:

```run
set -o noclobber
echo 'desk 2' > stock.txt
cat stock.txt
```

```output
-bash: stock.txt: cannot overwrite existing file
lamp 4
chair 9
```

The command wasn't started. This isn't about permissions, so `sudo` or `chmod` change nothing.

First look whether you need what's in the file. The option is there to make you ask.

## Overwrite it this once

`>|` means "yes, replace it":

```run
echo 'desk 2' >| stock.txt
cat stock.txt
```

```output
desk 2
```

To keep the old lines and add the new one, use `>>`. That is always allowed. So is `> /dev/null`: only ordinary files
are protected.

`&>` has no such form. To send errors to the file as well, write `>| build.log 2>&1`.

## Who switched it on?

You can ask Bash for the present state:

```run
shopt -o noclobber
```

```output
noclobber      	on
```

If you didn't do it, it's in one of the files that Bash reads when it starts, your own or one for all users:

```sh
grep -n -E 'noclobber|set -C' ~/.bashrc ~/.bash_profile /etc/profile /etc/bash.bashrc /etc/profile.d/*.sh
```

`set -C` is the short spelling of the same thing. To switch it off for this terminal:

```run
set +o noclobber
echo 'desk 3' > stock.txt
cat stock.txt
```

```output
desk 3
```

Remember that `+` switches off and `-` switches on.

## It works in a script, but not at the prompt

A script that you start is run by a new Bash, and that doesn't take over the option. So `>` overwrites there without
asking, whatever your terminal does:

```run
set -o noclobber
bash nightly.sh
bash nightly.sh
echo '43 orders' > report.txt
set +o noclobber
```

```output
-bash: report.txt: cannot overwrite existing file
```

Only the last line failed, the one typed here. It's different with `source nightly.sh`, because then your own shell reads
the lines.

If a script contains `set -o noclobber` or `set -C` itself, somebody wanted that. Then use `>|` where overwriting is right.

## Make use of it in a script

With the option, creating the file and checking whether it exists are one single step. If two copies of a script do that at
the same time, only one of them succeeds:

```run
cat > export.sh <<'END'
#!/bin/bash
if ( set -C; echo "$$" > /tmp/export.lock ) 2> /dev/null; then
  trap 'rm -f /tmp/export.lock' EXIT
  echo "exporting"
else
  echo "another export is running" >&2
  exit 1
fi
END
bash export.sh
touch /tmp/export.lock
bash export.sh
```

```output
exporting
another export is running
```

The brackets limit the option to this one line. If the script is killed, its lock file stays behind. `flock` doesn't have
this problem: see [Only one copy at a time](/howto/only-one-copy-at-a-time/).

## What it doesn't protect

Only the redirections of the shell refuse. These replace a file as always:

| Command | How to protect the file |
|---|---|
| `cp`, `mv` | `-i` asks, `-n` never overwrites |
| `tee` | Nothing. With `-a`, it adds to the file |
| `sed -i`, `sort -o` | Nothing. Make a copy first |
| `curl -o` | `--no-clobber` saves the new one under another name, such as `page.html.1` |
| `wget -O` | `-nc` downloads nothing if the file exists |

## In other shells

- zsh: `file exists: stock.txt`. `>|` works there too.
- `sh` on Debian and Ubuntu: `cannot create stock.txt: File exists`.

## Usual mistakes

- **`rm stock.txt` before every command.** Between the two steps there is no file at all. `>|` is shorter and safer.
- **Relying on it.** On another machine, or in a script, the option is off. If you get used to a question, you'll miss it
  where it matters.
