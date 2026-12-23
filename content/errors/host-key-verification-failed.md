---
title: "Host key verification failed"
description: The server showed ssh another key than last time, or one it has never seen. Find out why before you accept it.
category: Running commands
keywords: ["REMOTE HOST IDENTIFICATION HAS CHANGED", "offending key in known_hosts", "known_hosts", "man-in-the-middle", "authenticity of host can't be established", "ssh-keygen -R", fingerprint changed, "Warning: Permanently added to the list of known hosts"]
related: [commands/ssh, commands/ssh-keygen, errors/permission-denied-publickey, guides/ssh-keys]
exercises: [log-in-with-a-key]
setup: |
  host_names web01
  dropbear -s -p 127.0.0.1:22 -r /etc/dropbear/dropbear_ed25519_host_key
  mkdir -p .ssh
  chmod 700 .ssh
  ssh-keygen -q -t ed25519 -N '' -C old-server -f /tmp/old-server
  printf 'web01 %s\n' "$(cut -d ' ' -f 1,2 /tmp/old-server.pub)" > .ssh/known_hosts
---

## What it means

Every SSH server has a key of its own, which proves that it's the same machine as last time. Your
computer remembers it in `~/.ssh/known_hosts`. Here the remembered key and the one the server showed
don't match, so `ssh` refuses to connect:

```run
ssh web01
```

```output
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@    WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!     @
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
IT IS POSSIBLE THAT SOMEONE IS DOING SOMETHING NASTY!
Someone could be eavesdropping on you right now (man-in-the-middle attack)!
It is also possible that a host key has just been changed.
The fingerprint for the ED25519 key sent by the remote host is
SHA256:…
Please contact your system administrator.
Add correct host key in /home/learner/.ssh/known_hosts to get rid of this message.
Offending ED25519 key in /home/learner/.ssh/known_hosts:1
Host key for web01 has changed and you have requested strict checking.
Host key verification failed.
```

No password was sent. `git`, `scp` and `rsync` use `ssh`, so they show the same lines and then a message
of their own, such as `fatal: Could not read from remote repository.` If you only see the last line,
[the reason is another one](#no-warning-only-the-last-line).

## Is there a harmless reason?

Usually, yes:

- the server was installed again, or replaced by a new one with the same name,
- the address now belongs to another machine, which is common in clouds and home networks,
- a virtual machine or a container was created again.

Ask the person who looks after the server, or your colleagues, whether something like that happened. If
nobody knows of a change, don't connect: somebody between you and the server could read everything,
passwords included.

## Compare the fingerprint

The warning shows the fingerprint of the new key, `SHA256:…`. Whoever has access to the server in
another way, for example through the provider's web console, can display the real one:

```sh
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

If both are the same, it's the right machine. GitHub, GitLab and others publish their fingerprints in
their documentation.

## Forget the old key

Once you know that the change is genuine, remove the old key of this server:

```run
ssh-keygen -R web01
```

```output
# Host web01 found: line 1
/home/learner/.ssh/known_hosts updated.
Original contents retained as /home/learner/.ssh/known_hosts.old
```

On Ubuntu and Debian, the warning itself contains the complete command. The next `ssh web01` treats the
machine like a new server and asks. Compare the fingerprint, then answer `yes`:

```
The authenticity of host 'web01 (127.0.0.1)' can't be established.
ED25519 key fingerprint is SHA256:….
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

If the server is known under several names or by its address too, remove each of them. For a port other
than 22, the name is written like this: `ssh-keygen -R '[web01]:2222'`.

## No warning, only the last line

Then the server isn't known yet, and nobody could answer the question. In a script, a cron job or a
build server, there is no keyboard:

```run
ssh -o BatchMode=yes web01
```

```output
Host key verification failed.
```

Connect once by hand as the same user that runs the job, and it's known from then on. Remember that a
job started with `sudo` uses the `known_hosts` of root.

Where nobody can do that, as in a container, add the key in advance. `ssh-keyscan` fetches it, and
`ssh-keygen -lf` shows its fingerprint, to compare before you use it:

```sh
ssh-keyscan github.com > github.keys
ssh-keygen -lf github.keys
cat github.keys >> ~/.ssh/known_hosts
```

For machines that are created automatically, `-o StrictHostKeyChecking=accept-new` accepts a server that
was never seen before, but still refuses a changed key.

## Usual mistakes

- **`Warning: Permanently added 'web01' (ED25519) to the list of known hosts.`** is no error. `ssh` has just stored the key of a new machine, and
  says so once.
- **`StrictHostKeyChecking no`** from a web page. It accepts every new server without asking, and connects
  even when a key has changed.
- **Deleting the whole `known_hosts`.** Then every server is unknown, and you can't tell any more if one
  of them has changed. `ssh-keygen -R` removes only one.
