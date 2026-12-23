---
title: mkfifo
description: Creates a named pipe, a file name through which one program hands its output directly to another.
category: Files and folders
keywords: [named pipe, fifo, pipe with a name, connect two programs, send data between two terminals, queue for a worker, prw, interprocess communication]
usage: mkfifo [-m MODE] NAME...
options:
  - flags: ["-m", "--mode"]
    arg: MODE
    text: Set the permissions of the pipe, such as 600 so that only you can use it.
related: [syntax/pipe, syntax/process-substitution, syntax/background, commands/mktemp, commands/tee, syntax/coproc]
exercises: []
setup: |
  cat > export.sh <<'SCRIPT'
  #!/bin/bash
  # Writes today's orders to the file you name.
  printf '1001,desk lamp\n1002,office chair\n' > "$1"
  echo "2 orders written to $1"
  SCRIPT
  chmod +x export.sh
  cat > printer.sh <<'SCRIPT'
  #!/bin/bash
  while read -r order; do
    if [ "$order" = stop ]; then break; fi
    echo "label for order $order"
  done <> labels
  SCRIPT
---

## A pipe with a name

The pipe `|` connects two commands on the same line. A **named pipe** does the same for programs that are started in
different places: one writes to the name, the other reads from it.

```run
mkfifo labels
ls -l labels
```

```output
prw-r--r-- 1 learner learner 0 … labels
```

The `p` at the beginning stands for pipe. It looks like a file, but nothing is ever stored in it. What one side writes goes
straight to the other. That's why its size stays 0.

```run
echo "order 1001" > labels &
cat labels
```

```output
...
order 1001
...
```

`&` runs the first command in the background, because it has to **wait**: a program that opens the pipe for writing stands
still until somebody reads, and the other way round. In two terminals you don't need the `&`. Type `cat labels` in one, and
`echo "order 1001" > labels` in the other.

## For a program that insists on a file name

This is the most common reason. `export.sh` only writes to a file. With a named pipe, its output can be compressed on the way,
and the large version never takes up space on the disk:

```run
mkfifo orders.pipe
gzip < orders.pipe > orders.csv.gz &
./export.sh orders.pipe
wait
zcat orders.csv.gz
```

```output
...
2 orders written to orders.pipe
...
1001,desk lamp
1002,office chair
```

Start the reader first, then the writer. `wait` waits until `gzip` has finished.

In Bash there's a shorter way: `./export.sh >(gzip > orders.csv.gz)`. It makes the pipe and removes it again. See
[process substitution](/syntax/process-substitution/). `mkfifo` is for other shells, and for programs that are started
separately.

## A queue for a worker

One script waits for work, and others hand it over whenever they have some:

```run
cat printer.sh
bash printer.sh > printed.log &
echo 1001 > labels
echo 1002 > labels
echo stop > labels
wait
cat printed.log
```

```output
#!/bin/bash
while read -r order; do
  if [ "$order" = stop ]; then break; fi
  echo "label for order $order"
done <> labels
...
label for order 1001
label for order 1002
```

A reader sees the end of the input as soon as the last writer has closed the pipe. With `done < labels` the loop would end
after the first order. `<>` opens the pipe for reading and writing, so the script itself keeps it open.

This is enough for small things on one machine. What is in the pipe is lost when the worker stops. For work that must not get
lost, keep files in a folder or use a real queue.

## Tidy up

A named pipe stays until you delete it, like any file:

```run
rm labels orders.pipe
```

In a script, put it in a private folder and let a [trap](/syntax/trap/) remove it:

```sh
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
mkfifo "$dir/orders"
```

## Usual mistakes

- **The command hangs.** Nobody is at the other end. Start the other program, or press Ctrl+C.
- **It has become an ordinary file.** If the pipe is missing, `echo 1001 > labels` creates a file with this name, and the worker
  never hears of it. `[ -p labels ]` tests whether it is a pipe.
- **`mkfifo: cannot create fifo 'labels': File exists`.** It's left over from the last run. In a script, write
  `[ -p labels ] || mkfifo labels`.
- **Two readers at one pipe** don't both get everything. Each piece of data goes to one of them.
- **Other users can read what's meant for you.** With the usual permissions, `rw-r--r--`, everybody may read from the pipe. For
  anything private: `mkfifo -m 600 labels`.
- **On a network share**, a pipe only connects programs on the same machine.
