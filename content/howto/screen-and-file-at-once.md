---
title: How do I show output on the screen and save it in a file at once?
description: Send the output of a command or of a whole script to the screen and to a log file at the same time with tee, errors included.
category: Inside a script
keywords: [tee, output to file and terminal, log and display, save output and show it, duplicate output, tee stderr, exec tee, print to stdout and file]
related: [commands/tee, howto/write-a-log, syntax/redirect-errors, syntax/process-substitution]
exercises: [watch-and-keep, everything-in-one-log]
setup: |
  cat > backup.sh <<'EOS'
  #!/bin/bash
  echo "copying photos"
  echo "photos/lamp.jpg: cannot read" >&2
  echo "copying orders"
  exit 3
  EOS
  chmod +x backup.sh
---

```run
./backup.sh 2>&1 | tee backup.log
```

```output
copying photos
photos/lamp.jpg: cannot read
copying orders
```

`tee` writes what it reads into the file and passes it on to the screen. `2>&1` sends the error messages through
the pipe too. Without it, they'd be on the screen but not in the file.

`tee` replaces the file. `tee -a` adds to the end instead.

## Did the command work?

A pipeline has the exit status of its last command, and that's `tee`. In a script, `set -o pipefail` makes the
failure of any part count:

```run
cat > nightly.sh <<'END'
#!/bin/bash
set -o pipefail
if ./backup.sh 2>&1 | tee backup.log; then
  echo "all right"
else
  echo "the backup failed with status $?"
fi
END
bash nightly.sh
```

```output
copying photos
photos/lamp.jpg: cannot read
copying orders
the backup failed with status 3
```

## The whole script

Put the work into a function, and send the output of the function through `tee`:

```run
cat > weekly.sh <<'END'
#!/bin/bash
set -euo pipefail
main() {
  echo "== week $1"
  ls orders.csv
  echo "never reached"
}
main "$@" 2>&1 | tee -a "$HOME/weekly.log"
END
bash weekly.sh 12; echo "exit status: $?"
wc -l < weekly.log
```

```output
== week 12
ls: cannot access 'orders.csv': No such file or directory
exit status: 2
2
```

`set -e` still stops the work at the first error, and thanks to `pipefail` the script ends with its status.
`main` runs in a copy of the shell here: variables that it sets aren't there after the last line.

## Details only in the file

Often the screen needs a few words, and the file everything. Give each its own way:

```sh
logfile=$HOME/pack.log
say() { echo "$*" | tee -a "$logfile"; }

say "packing"
tar -cvzf photos.tar.gz photos >> "$logfile" 2>&1
say "done, details in $logfile"
```

## Usual mistakes

- **The colours are gone.** The command notices that it writes into a pipe and leaves them out. Many have an
  option against that, such as `--color=always`, but then the codes for the colours are in the file too.
- **The output comes late, all at once.** Many programs save up their output when it goes into a pipe. Try
  `stdbuf -oL ./command | tee file`.
- **`exec > >(tee -a "$logfile") 2>&1`** at the top of a script is a shorter form you'll find. The script
  doesn't wait for this `tee`: the prompt can appear before the last lines. The function above has no such
  problem.
- **`sudo ./backup.sh | tee /var/log/backup.log`** gives `Permission denied`, because the `sudo` doesn't apply to
  `tee`. Write `sudo ./backup.sh | sudo tee /var/log/backup.log`.
