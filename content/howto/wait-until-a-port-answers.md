---
title: How do I wait until a port answers?
description: Let a script wait until a database or web server accepts connections, with a time limit, using only Bash, nc or curl.
category: Network
keywords: [wait for port, wait-for-it, wait for database, wait until server is up, docker wait for service, tcp port check, nc -z, /dev/tcp, connection refused]
related: [howto/try-again-when-it-fails, commands/nc, commands/timeout, errors/connection-refused, howto/what-uses-this-port]
exercises: [wait-for-port, until-it-works]
setup: |
  mkdir -p www
  echo ok > www/health
  cat > start-shop.sh <<'EOS'
  #!/bin/bash
  # The server needs three seconds until it answers on port 8080.
  (sleep 3; busybox-extras httpd -p 127.0.0.1:8080 -h ~/www) > /dev/null 2>&1 &
  echo "starting the shop"
  EOS
  chmod +x start-shop.sh
---

```sh
timeout 30 bash -c 'until true < "/dev/tcp/$1/$2"; do sleep 1; done' \
  _ localhost 5432 2> /dev/null
```

The line tries once a second to open a connection to port 5432, and ends as soon as it works. After 30 seconds
`timeout` ends it, with exit status 124. `/dev/tcp/HOST/PORT` isn't a file, but Bash's own way to open a
connection, so no other program is needed. The two words after `_` arrive in the small script as `$1` and `$2`. The
part `2> /dev/null` hides the message for each failed try.

In a script, react if it takes too long. This function looks at the clock itself, because `timeout 30` in a script
would also keep Ctrl+C from working for the whole 30 seconds:

```run
cat > deploy.sh <<'END'
#!/bin/bash
set -euo pipefail

# wait_for_port HOST PORT SECONDS
wait_for_port() {
  local end=$(( SECONDS + $3 ))
  until timeout 2 bash -c 'true < "/dev/tcp/$1/$2"' _ "$1" "$2"; do
    if (( SECONDS >= end )); then return 1; fi
    sleep 1
  done 2> /dev/null
}

./start-shop.sh
if ! wait_for_port localhost 8080 30; then
  echo "the shop doesn't answer after 30 seconds" >&2
  exit 1
fi
echo "the shop is ready"
END
bash deploy.sh
```

```output
starting the shop
the shop is ready
```

`timeout 2` is for machines that don't refuse the connection but say nothing at all. Without it, a single try can
take minutes.

If nothing ever listens, the line from the top ends with 124:

```run
timeout 2 bash -c 'until true < /dev/tcp/localhost/5432; do sleep 1; done' \
  2> /dev/null
echo "exit status: $?"
```

```output
exit status: 124
```

## An open port isn't always enough

Many servers open the port first and are ready a little later. If the service offers a better test, use that.
For a website, ask for a page; `-f` counts errors such as 503 as "not yet":

```run
timeout 30 bash -c 'until curl -fs -m 2 -o /dev/null "$1"; do sleep 1; done' \
  _ http://localhost:8080/health && echo "healthy"
```

```output
healthy
```

Databases have a program for this. Put it in the place of `curl`: `pg_isready -q -h localhost` for PostgreSQL,
`mysqladmin ping -h localhost --silent` for MySQL.

## With nc

In `sh`, or if you find it easier to read, `nc -z` tests a port:

```sh
timeout 30 sh -c 'until nc -z localhost 5432; do sleep 1; done'
```

Not every system has `nc`. The usual Debian and Ubuntu images for containers don't.

## In Docker Compose

Compose can wait by itself, without a script. Give the database a `healthcheck`, and the application this:

```
depends_on:
  db:
    condition: service_healthy
```

## Usual mistakes

- **`sleep 10` and hope.** That's too long on most days, and too short on the day that matters.
- **No time limit.** If the server doesn't start, the script waits for ever, and nobody notices.
- **`localhost` in a container** is the container itself. Use the name of the other service, as in `db`.
- **`cannot open /dev/tcp/…: No such file`**: the line ran in `sh`, which doesn't know this. It has to be
  `bash -c`.
