---
title: read
description: Reads one line of input into variables, from the keyboard, a file or another command.
category: Shell built-ins
keywords: [ask the user, user input, prompt, read a line, split a line, password input, press any key]
usage: read [-r] [-p PROMPT] [OPTION]... [NAME]...
options:
  - flags: ["-r"]
    text: Keep backslashes in the input as they are.
  - flags: ["-p"]
    arg: PROMPT
    text: Show this text first, without a line break, when the input comes from a keyboard.
  - flags: ["-s"]
    text: Hide what is typed, for passwords.
  - flags: ["-t"]
    arg: SECONDS
    text: Give up when no complete line arrives within this many seconds.
  - flags: ["-n"]
    arg: NUM
    text: Stop after NUM characters, without waiting for Enter. Pressing Enter earlier also ends the input.
  - flags: ["-N"]
    arg: NUM
    text: Read exactly NUM characters, line breaks included.
  - flags: ["-a"]
    arg: ARRAY
    text: Put the words of the line into this array.
  - flags: ["-d"]
    arg: CHAR
    text: Read up to this character instead of up to the end of the line. An empty text ('') means the null byte.
  - flags: ["-e"]
    text: Let the person edit the line with the arrow keys and Tab, as at the prompt.
  - flags: ["-i"]
    arg: TEXT
    text: Start with this text already typed in. Works together with -e.
  - flags: ["-u"]
    arg: FD
    text: Read from this file descriptor instead of the normal input.
related: [syntax/read-lines, syntax/here-string, commands/mapfile, syntax/case]
exercises: [ask-the-user, line-by-line, split-the-record, a-careful-loop, password-check]
setup: |
  printf 'desk;140;12\nlamp;25;40\n' > stock.csv
  cat > order.sh <<'EOF'
  #!/bin/bash
  read -r -p "Which product? " product
  echo "Ordering: $product"
  EOF
  chmod +x order.sh
---

## Ask a question

`-p` shows the question. The answer ends up in the variable you name:

```sh
read -r -p "Which product? " product
echo "Ordering: $product"
```

Run a script with these lines, and it waits until you've typed an answer and pressed Enter. To try it out
without typing, hand it a text with `<<<`. The question isn't shown then:

```run
cat order.sh
./order.sh <<< 'desk lamp'
```

```output
#!/bin/bash
read -r -p "Which product? " product
echo "Ordering: $product"
Ordering: desk lamp
```

Always write `-r`. Without it, `read` removes backslashes:

```run
read folder <<< 'C:\new'; echo "$folder"
read -r folder <<< 'C:\new'; echo "$folder"
```

```output
C:new
C:\new
```

## Ask for yes, a password or one key

```sh
read -r -p "Delete the old backups? [y/N] " answer
[[ $answer == [yY]* ]] || exit 1

read -r -s -p "Password: " password; echo
read -r -n 1 -p "Press any key to go on"; echo
```

With `-s` and `-n` the cursor stays on the line, so `echo` starts a new one.

## Split a line into parts

Give several names. Each gets one word, and the last gets all the rest:

```run
read -r first rest <<< 'Ada Lovelace, London'
echo "$first / $rest"
```

```output
Ada / Lovelace, London
```

`IFS` holds the characters that separate the parts. Written in front of `read`, it only counts for that one
command:

```run
IFS=';' read -r product price stock < stock.csv
echo "$product costs $price, $stock left"
```

```output
desk costs 140, 12 left
```

`-a` puts the parts into an array: `IFS=';' read -r -a fields < stock.csv`.

## Go through a file line by line

`read` takes one line at a time and fails at the end of the file, which ends the loop:

```run
while IFS=';' read -r product price stock; do
  echo "$product: $((price * stock))"
done < stock.csv
```

```output
desk: 1680
lamp: 1000
```

To keep whole lines exactly, with their leading spaces, empty `IFS`: `while IFS= read -r line`.

## Don't wait for ever

With `-t`, `read` gives up after some seconds and returns a status above 128, so a script can go on with a
default:

```run
read -r -t 1 colour || echo "no answer, using blue"
```

```output
no answer, using blue
```

## Usual mistakes

- **`echo Ada | read -r name` leaves `name` empty.** Every part of a pipeline runs in its own copy of the
  shell. Write `read -r name <<< Ada`, or `read -r name < <(command)`.
- **`read -r $name`**: give the variable's name, without `$`.
- **The last line of a file is skipped.** When it has no line break at the end, `read` fills the variable but
  reports the end. Write `while IFS= read -r line || [[ -n $line ]]; do`.
- **`read: -p: no coprocess`**: the shell is zsh, as in the terminal of a Mac, where `-p` means something else.
  Put the lines in a Bash script.
- **`Illegal option -s`, or `-a`**: the script was started with `sh`, whose `read` knows fewer options. Run it
  with `bash`.
