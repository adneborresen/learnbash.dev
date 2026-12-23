---
title: "Here-document: `<<`"
description: Give a command several lines of input directly in the script, up to an end marker such as EOF.
category: Input and output
keywords: [heredoc, "cat << EOF", multiline string, multi-line text, write several lines to a file, EOF, print a block of text]
related: [syntax/here-string, syntax/redirect-output, syntax/redirect-input, commands/cat, commands/tee]
exercises: [several-lines-at-once]
---

## Print several lines

```run
name=Ada
cat << EOF
Hello $name,

your order is on its way.
EOF
```

```output
Hello Ada,

your order is on its way.
```

The lines between `<< EOF` and a line that is only `EOF` become the input of the command, here `cat`, which
prints them. `EOF` is just a word that you choose. `END` or `TEXT` does the same, as long as it isn't a line of
the text itself.

## Write a file

```run
cat > shop.conf << 'EOF'
name=Lamps and more
path=$HOME/shop
currency=EUR
EOF
cat shop.conf
```

```output
name=Lamps and more
path=$HOME/shop
currency=EUR
```

With `>>` instead of `>`, the lines are added to the end of the file.

To put several lines into a *variable*, you don't need a here-document. A text in quotes can go over several lines:

```run
greeting="Hello,

your order is on its way."
echo "$greeting"
```

```output
Hello,

your order is on its way.
```

## With or without quotes

The quotes around `EOF` make the difference above:

| Marker | `$name`, `$(date)`, `\` |
|---|---|
| `<< EOF` | are filled in, as in double quotes |
| `<< 'EOF'` | stay exactly as they are |

Use the quotes unless you want something filled in. In particular when you write a script with a here-document,
its variables must not be replaced too early. If the text is in a file of its own, see [how to fill in a template](/howto/fill-in-a-template/).

Without quotes, a backslash protects a single dollar sign:

```run
price=25
cat << EOF
The price is $price dollars, written \$25.
Next year: $(( price + 5 ))
EOF
```

```output
The price is 25 dollars, written $25.
Next year: 30
```

## Any command can read it

```run
sort -n << EOF
140 desk
25 lamp
700 sofa
EOF
```

```output
25 lamp
140 desk
700 sofa
```

More redirections and a pipe go on the *first* line, behind the marker:

```run
grep -v '^#' << EOF | sort > servers.txt
# name
web02
web01
EOF
cat servers.txt
```

```output
web01
web02
```

To write a file as root, use `sudo tee /etc/shop.conf > /dev/null << 'EOF'`. To run several commands on a server,
use `ssh web01 bash << 'EOF'`.

## Indented in a script

The end marker must stand at the start of its line. That looks odd inside an `if` or a function. With `<<-`, Bash
removes all **tabs** at the start of the lines, also before the marker:

```sh
usage() {
	cat <<- EOF
		Usage: backup.sh [-v] FOLDER
		Copies FOLDER to the backup server.
	EOF
}
```

It only works with tabs, not with spaces. If your editor turns tabs into spaces, leave the text at the start of
the line.

## Usual mistakes

- **``here-document at line 3 delimited by end-of-file (wanted `EOF')``**: the marker wasn't found.
  Look for spaces before or *after* it, or for a different spelling.
- **Variables are empty in the file you wrote.** They were filled in while writing. Quote the marker: `<< 'EOF'`.
- **`echo << EOF`** prints an empty line. `echo` doesn't read any input. Use `cat`.
- **At the prompt, nothing happens** and `>` appears: Bash is waiting for the marker. Type it alone on a line, or
  press Ctrl+C.
- **For a single line**, a [here-string](/syntax/here-string/) is shorter: `<<< "text"`.
