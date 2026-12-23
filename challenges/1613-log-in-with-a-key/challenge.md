---
id: log-in-with-a-key
title: Log in with a key
module: servers
concept: "Putting your public key on a server and logging in there"
introduces: [ssh]
reuses: [ssh-keygen, cat]
check: state
show_solution: false
---

## Story

The shop's website is moving to a new server, `web01`. You are going to look after it. Your key pair is
ready in `~/.ssh`, but the server has never seen it. For today it still accepts a password, and Siobhan
has written it down for you in `~/access.txt`.

Tonight she switches the passwords off. After that, only those whose key is on the server get in.

## Goal

Put your **public** key on `web01`, for the user `shop`. In the end, this logs you in without asking for
a password, and without any options:

```sh
ssh shop@web01
```

You are not the only one who works there. Tariq's key is on the server already, and he still wants to
get in tomorrow.

(On this practice machine, `web01` is the machine itself under a second name. But you get there through
the network, like to any other server. There, you are the user `shop`, with a home folder of your own.
`exit` brings you back.)

## Hint 1

On the server there is a list of public keys for each user. Whoever has the private half of one of them
is let in. So your key has to be added to the list of `shop`, over there. As long as the password works,
you can do that yourself, and there is a command that does nothing else.

## Hint 2

The command is `ssh-copy-id`, and it wants to know who and where, just like `ssh`: `USER@SERVER`. It
logs in once with the password and adds your key to the end of the list.

First you will be asked whether you trust this server, because your machine sees it for the first time.
Compare the fingerprint with the one in `~/access.txt`, and answer `yes`.

## Hint 3

Run `ssh-copy-id shop@web01`. Answer `yes`, then type the password from `~/access.txt`. You don't see
anything while you type it, not even stars.

Then `ssh shop@web01` should let you in at once. Look around with `ls` and `whoami`, and leave with
`exit`.

## Explanation

**`ssh USER@SERVER`** opens a shell on another machine. What you type now runs there, and what it prints
comes back to you. Look at the prompt when you aren't sure where you are. `exit` or
<kbd>Ctrl</kbd>+<kbd>D</kbd> ends it.

With a command behind it, `ssh` runs only that and comes straight back. That's how scripts use it:

```sh
ssh shop@web01 df -h
ssh shop@web01 'tail -n 5 ~/www/*.log'
```

Quotes make sure that the server expands the `*`, not your own shell.

**The list of keys** is the file `~/.ssh/authorized_keys` of the user on the server, with one public key
on each line. `ssh-copy-id` adds yours, and creates the folder with the right permissions if needed. By
hand it would be:

```sh
cat ~/.ssh/id_ed25519.pub | ssh shop@web01 'mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys'
```

With a single `>` in there, Tariq would have lost his access.

**The question at the beginning** is about the other direction. The server also has a key, and it proves
with it that it is the machine you mean. `ssh` can't know that on the first day, so it asks you. Your
`yes` is remembered in `~/.ssh/known_hosts`. If one day a large warning says
`REMOTE HOST IDENTIFICATION HAS CHANGED`, either the server was set up anew, or somebody is pretending
to be it. Ask before you go on.

If it still says `Permission denied (publickey)`, it's nearly always one of these:

| Reason | How to notice |
|---|---|
| the wrong user | `ssh web01` without `shop@` tries the name you have here |
| the wrong list | the key must be in `authorized_keys` on the **server**, not in the one on your own machine |
| your private key is readable for others | `ssh` warns: `UNPROTECTED PRIVATE KEY FILE` |
| others may write to `~/.ssh` or `authorized_keys` on the server | the server ignores the list and only says so in its own log |

For the last one: `700` for the folder and `600` for the file are always right. `ssh -v shop@web01`
shows step by step which keys are tried, and what the server says to them.
