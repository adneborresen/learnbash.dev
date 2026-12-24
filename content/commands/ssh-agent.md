---
title: ssh-agent
description: Keeps your unlocked SSH keys in memory, where ssh-add puts them, so that you type the passphrase only once.
category: Network
keywords: [ssh-add, enter passphrase for key, passphrase every time, remember ssh key, could not open a connection to your authentication agent, SSH_AUTH_SOCK, AddKeysToAgent]
usage: ssh-agent [OPTION]... [COMMAND]
options:
  - flags: ["-s"]
    text: Print the commands for Bash and similar shells; this is normally the case anyway.
  - flags: ["-c"]
    text: Print the commands for csh, a shell with another way of writing them.
  - flags: ["-k"]
    text: End the agent that SSH_AGENT_PID points to.
  - flags: ["-t"]
    arg: TIME
    text: Forget each key after this time, such as 8h, unless ssh-add says something else.
  - flags: ["-a"]
    arg: SOCKET
    text: Listen at this place instead of a new one each time, so that all terminals can find the agent.
  - flags: ["-D"]
    text: Stay in the foreground, for a service manager such as systemd.
related: [commands/ssh-keygen, commands/ssh, commands/ssh-copy-id, errors/too-many-authentication-failures, guides/ssh-keys]
exercises: []
setup: |
  start_ssh_server
  host_names web01
  mkdir -p .ssh
  ssh-keygen -q -t ed25519 -N '' -C ada@laptop -f .ssh/id_ed25519
  cp .ssh/id_ed25519.pub .ssh/authorized_keys
  sed 's/^/web01 /' /etc/dropbear/dropbear_ed25519_host_key.pub > .ssh/known_hosts
  chmod 700 .ssh
  chmod 600 .ssh/id_ed25519 .ssh/authorized_keys
---

## Type the passphrase only once

Your key has a passphrase, and `ssh` asks for it at every login. An agent is a small program that keeps the
unlocked key in memory and answers for you. On a Mac and on most Linux desktops, one is running already. Then
this is enough:

```sh
ssh-add ~/.ssh/id_ed25519
```

If it says that it can't connect to an agent, start one first:

```run
ssh-add ~/.ssh/id_ed25519
eval "$(ssh-agent)"
ssh-add ~/.ssh/id_ed25519
```

```output
Could not open a connection to your authentication agent.
Agent pid …
Identity added: /home/learner/.ssh/id_ed25519 (ada@laptop)
```

Between the last two lines, `ssh-add` asks for the passphrase. (The key on this practice machine has none, so it
doesn't ask.) From now on `ssh`, `scp`, `rsync` and Git use the key without a question.

## Why `eval`?

`ssh` finds the agent through the variable `SSH_AUTH_SOCK`. No program can set a variable in the shell that
started it, so the agent prints the commands that would do it:

```sh
ssh-agent
```

```
SSH_AUTH_SOCK=/tmp/ssh-q3kXhPz0Yd1T/agent.4211; export SSH_AUTH_SOCK;
SSH_AGENT_PID=4212; export SSH_AGENT_PID;
echo Agent pid 4212;
```

[`eval`](/commands/eval/) runs that text in your shell. Without it, an agent is started, but nothing knows where
it is. (Since OpenSSH 10.1, the path begins with `~/.ssh/agent/` instead of `/tmp`.)

## Why does it ask again in every new terminal?

Because the variable exists only in the shell where you typed `eval`, and in programs started from there. A new
terminal knows nothing of it. Three ways out:

**Let `ssh` add the key itself.** With this in `~/.ssh/config`, you never need `ssh-add`: the first login asks, and
the key goes into the agent. It helps if your desktop runs an agent for all terminals.

```
Host *
    AddKeysToAgent yes
```

On a Mac, `UseKeychain yes` below it also remembers the passphrase after a restart.

**One agent for all terminals.** On a server or in WSL, where nothing starts an agent for you, put this at the end
of `~/.bashrc`:

```sh
if [ -z "$SSH_AUTH_SOCK" ]; then
  export SSH_AUTH_SOCK=~/.ssh/agent.sock
  ssh-add -l > /dev/null 2>&1
  if [ $? -eq 2 ]; then
    rm -f "$SSH_AUTH_SOCK"
    ssh-agent -a "$SSH_AUTH_SOCK" > /dev/null
  fi
fi
```

`-a` gives the agent a fixed place. `ssh-add -l` fails with 2 only if nobody answers there, and only then a new
agent is started. So all terminals share one. It also stays when you log out, until the machine is restarted, so
add keys with a time limit there: `ssh-add -t 8h`.

**Only for one command.** The agent ends together with the script:

```sh
ssh-agent bash -c 'ssh-add ~/.ssh/id_ed25519 && ./deploy-to-all-servers.sh'
```

## Which keys does it have?

```run
ssh-add -l
```

```output
256 SHA256:… ada@laptop (ED25519)
```

| Command | What it does |
|---|---|
| `ssh-add` | adds the keys with the usual names, such as `~/.ssh/id_ed25519` |
| `ssh-add -t 8h FILE` | adds a key for eight hours only |
| `ssh-add -l` | lists the keys |
| `ssh-add -L` | shows the public keys in full, to copy them |
| `ssh-add -d FILE` | removes one key from the agent |
| `ssh-add -D` | removes all of them |

Removing means only that the agent forgets the key. The file stays. `-D` is a good habit before you leave a
machine that others use as well:

```run
ssh-add -D
ssh-add -l
```

```output
All identities removed.
The agent has no identities.
```

`eval "$(ssh-agent -k)"` ends the agent itself.

## Usual mistakes

- **"Could not open a connection to your authentication agent"**: `SSH_AUTH_SOCK` isn't set in this shell. Start
  an agent with `eval`, as above.
- **"Error connecting to agent"**: the variable is set, but the agent behind it has ended. Start a new one.
- **`eval "$(ssh-agent)"` in `~/.bashrc`.** Every terminal then starts an agent of its own, each asks for the
  passphrase, and they all keep running. `pgrep -c ssh-agent` counts them.
- **`sudo ssh` asks for the passphrase or finds no key.** `sudo` doesn't pass the variable on, and root has other
  keys. Leave out `sudo`.
- **"Too many authentication failures"**: the agent holds many keys, and `ssh` tries one after the other until the
  server gives up. In `~/.ssh/config`, set `IdentityFile` and `IdentitiesOnly yes` for that server.
- **Forwarding the agent with `ssh -A`** to get from one server to the next. While you're connected, an
  administrator of that server can log in with your keys. `ssh -J gate web01` gets there without it.
