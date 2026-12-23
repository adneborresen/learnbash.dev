---
title: How do I try a command again when it fails?
description: Repeat a command until it works, with a limit, a pause that grows, and a function that does it for any command.
category: Inside a script
keywords: [retry, retry loop, repeat until success, exponential backoff, try 5 times, until loop, network error, attempts]
related: [howto/wait-until-a-port-answers, guides/use-a-web-api, syntax/while-loop, commands/timeout, commands/sleep, commands/curl]
exercises: [until-it-works, retry]
setup: |
  cat > import.sh <<'EOS'
  #!/bin/bash
  # fails twice, then works
  echo x >> .tries
  if (( $(wc -l < .tries) % 3 != 0 )); then
    echo "import: no connection" >&2
    exit 1
  fi
  echo "imported 12 orders"
  EOS
  chmod +x import.sh
---

```run
n=1
until ./import.sh; do
  if (( n == 5 )); then echo "failed $n times, giving up" >&2; break; fi
  n=$(( n + 1 ))
  sleep 2
done
```

```output
import: no connection
import: no connection
imported 12 orders
```

`until` runs the command and repeats the loop as long as it fails. The pause gives the other side time to
recover, and the limit makes sure that the loop ends. In a script, write `exit 1` instead of `break`: otherwise
it goes on as if nothing had happened.

## For any command: a function

```run
cat > nightly.sh <<'END'
#!/bin/bash
set -euo pipefail

# retry TRIES COMMAND...: pauses 1, 2, 4, 8 ... seconds in between
retry() {
  local tries=$1 pause=1 n=1
  shift
  until "$@"; do
    if (( n >= tries )); then
      echo "gave up after $n tries: $*" >&2
      return 1
    fi
    sleep "$pause"
    n=$(( n + 1 ))
    pause=$(( pause * 2 ))
  done
}

retry 5 ./import.sh
retry 2 ls /mnt/backup
echo "never reached"
END
bash nightly.sh; echo "exit status: $?"
```

```output
import: no connection
import: no connection
imported 12 orders
ls: cannot access '/mnt/backup': No such file or directory
ls: cannot access '/mnt/backup': No such file or directory
gave up after 2 tries: ls /mnt/backup
exit status: 1
```

`"$@"` is the command with its arguments, each one whole. The pause doubles each time: a short disturbance is
over soon, and a server that is overloaded isn't asked every second.

When it finally fails, the function returns 1, and `set -e` stops the script.

## Downloads

`curl` can do this itself, and knows which errors are worth another try:

```sh
curl -fsSL --retry 5 --retry-connrefused -m 60 -o prices.csv \
  https://shop.example.com/prices.csv
```

It repeats after a timeout and after answers such as 503, not after a 404, which won't get better. With
`--retry-connrefused` it also does so when nothing answers on the port. `-m 60` allows a minute for each try.

## Before you repeat something

- **Can it do harm twice?** Reading or copying is safe to repeat. An order or a payment may have arrived
  although the answer got lost. Then the second try orders again.
- **Can it hang?** A command that never ends never fails either. Give it a limit:
  `retry 5 timeout 30 ./import.sh`. (`timeout` can start programs and scripts, but not a function.)
- **Is it a temporary problem?** A wrong password or a missing file stays wrong. Repeating only delays the
  message, and some servers lock you out after a few wrong passwords.

## Usual mistakes

- **No limit.** `until ./import.sh; do :; done` never ends when the server is gone, and keeps the processor
  busy.
- **A pipe or a redirection** isn't part of the command. `retry 5 mysqldump shop | gzip` repeats only
  `mysqldump`, and the output of all tries ends up in `gzip`. Put the pipeline into a function and give `retry`
  its name.
- **`set -e` is off inside** a function that's called this way. Say in it what must work:
  `cd /srv/shop || return 1`. The guide to [strict mode](/guides/strict-mode/) explains why.
