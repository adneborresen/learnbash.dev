---
title: How do I run a command on several servers?
description: Loop over a list of servers with ssh, note the ones that failed, run a local script on all of them, or ask them all at the same time.
category: Inside a script
keywords: [ssh loop, multiple servers, run command on many hosts, ssh in a for loop, parallel ssh, run local script remotely, "ssh stops after first host", ansible, run script on remote machine]
related: [commands/ssh, guides/ssh-keys, guides/parallel, howto/loop-over-a-list, commands/rsync]
exercises: [once-for-each]
setup: |
  start_ssh_server
  host_names web01 db01
  echo '127.0.0.2 web03' >> /etc/hosts
  mkdir -p .ssh
  ssh-keygen -q -t ed25519 -N '' -C learner -f .ssh/id_ed25519
  cp .ssh/id_ed25519.pub .ssh/authorized_keys
  sed 's/^/web01,db01 /' /etc/dropbear/dropbear_ed25519_host_key.pub > .ssh/known_hosts
  chmod 700 .ssh
  chmod 600 .ssh/*
---

```sh
for server in web01 web02 db01; do
  echo "== $server"
  ssh -n -o BatchMode=yes -o ConnectTimeout=5 "$server" 'df -h /'
done
```

The command in quotes runs on the server, and its output appears here. This needs [SSH keys](/guides/ssh-keys/),
so that nobody has to type a password for each server. The options are for scripts:

- `-n` keeps `ssh` from reading input that belongs to the script.
- `BatchMode=yes` lets it fail instead of asking for a password. A server you've never logged in to fails too, with
  `Host key verification failed`: log in once by hand first, and confirm its key.
- `ConnectTimeout=5` gives up after five seconds if a server doesn't answer.

## Note which ones failed

One server that's switched off shouldn't stop the rest, and shouldn't go unnoticed either:

```run
cat > disk-space.sh <<'END'
#!/bin/bash
set -euo pipefail
servers=(web01 web03 db01)
options=(-n -o BatchMode=yes -o ConnectTimeout=5)
failed=()
for server in "${servers[@]}"; do
  echo "== $server"
  ssh "${options[@]}" "$server" 'df --output=pcent / | tail -n 1' ||
    failed+=("$server")
done
if (( ${#failed[@]} > 0 )); then
  echo "failed: ${failed[*]}" >&2
  exit 1
fi
END
bash disk-space.sh
```

```output
== web01
…%
== web03
ssh: connect to host web03 port 22: Connection refused
== db01
…%
failed: web03
```

(`web01` and `db01` are second names of this practice machine, and nothing answers at `web03`.) `ssh` ends with
the status of the command on the server, or with 255 if it couldn't connect.

## Run a script that is on your machine

`bash -s` reads the script from its input, so it needn't be copied first. Here the input is wanted, so there's
no `-n`:

```run
cat > greet.sh <<'END'
echo "$1 greets $(whoami) on $(uname -s)"
END
name="web shop"
ssh web01 "bash -s -- ${name@Q}" < greet.sh
```

```output
web shop greets learner on Linux
```

The shell on the server reads the line once more. `${name@Q}` puts quotes around the value, so that `web shop`
arrives as one word. For all servers, put the line in the loop.

## All at the same time

For many servers, start each `ssh` in the background. `sed` puts the name in front of each line, because the
answers arrive in any order:

```run
for server in web01 db01; do
  ssh -n "$server" uname -s 2>&1 | sed "s/^/$server: /" &
done | sort
```

```output
db01: Linux
web01: Linux
```

The [guide to parallel jobs](/guides/parallel/) shows how to limit their number and how to notice failures.

## Usual mistakes

- **The loop ends after the first server.** With `while IFS= read -r server; do …; done < servers.txt`, `ssh`
  reads the rest of the list as its own input. `-n` prevents that.
- **`$HOME` or `$(date)` in double quotes** is filled in on your machine, before `ssh` sees it. In single quotes
  it's filled in on the server.
- **`sudo` on the server asks for a password** and fails, because there's no terminal. `ssh -t`, without `-n`,
  gives it one when you're there to type.
- **Trying a change on all of them first.** Start with one server, look at the result, then run the loop.
- **The scripts get longer and longer.** To install and configure servers, use a tool made for that, such as
  Ansible. It also works over SSH, and only changes what isn't right yet.
