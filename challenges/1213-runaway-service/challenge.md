---
id: runaway-service
title: "Review: the runaway service"
module: processes
concept: "Everything from this part, on one machine in trouble"
introduces: []
reuses: [top, ps, pgrep, "kill -KILL", nohup, "&", ">", "2>&1", rm]
check: state
---

## Story

Three copies of `/opt/shop/mail-worker` send the shop's mails, one for each queue. Since this morning, one
of them has gone wild. It keeps the processor busy without a pause, and the customers of its queue haven't
received a single mail. The other two do their work.

Tomasz has already repaired the program. But a process that is running goes on with the version it was
started with. So the wild one has to go, and a new one has to take its place.

## Goal

1. The wild worker is gone. **The two healthy ones are never stopped**, not even for a moment.
2. A new worker for the same queue is running, once. You start it with `/opt/shop/mail-worker` and the name
   of the queue.
3. Everything the new one prints, error messages included, is in `~/mail-worker.log`.
4. It goes on when the terminal closes. At the end, type `close-terminal` to prove it.

If something refuses to work on the way, read closely what it says.

## Hint 1

Before you stop anything, be sure that you have the right one. Two things identify it: what it uses, and
the queue in its full command line. All three have the same name, so the name isn't enough.

## Hint 2

Does the wild one take no notice when you ask it to stop? There is a way that no process can refuse. But a
process that ends like that can't tidy up, and the new worker complains about what it has left behind. Make
sure that the old one has really ended, then remove that yourself.

## Hint 3

The command that starts the new worker has to take care of three things at once: the worker survives the
end of its terminal, it writes both kinds of output into the log, and you get your prompt back. Look into
the log before you close the terminal. In the new terminal, look at the log and the processes once more.

## Explanation

This is what looking after a machine often looks like, and the order of the steps matters:

| Step | Question | Tool |
|---|---|---|
| 1 | Who is it? | `top`, `ps aux --sort=-%cpu` |
| 2 | Which of several copies? | `pgrep -a NAME`, and compare the numbers |
| 3 | Will it end by itself? | `kill PID`, then wait a few seconds |
| 4 | If not | `kill -KILL PID` |
| 5 | What has it left behind? | lock files, half-written files |
| 6 | Start it again, and look whether it really works | `nohup … > LOG 2>&1 &`, `tail LOG` |

Usual mistakes:

- **`pkill mail-worker`** is quick, and stops the healthy ones as well. With several copies, use the process
  ID, or `pkill -f` with the full command line, after `pgrep -af` has shown what it matches.
- **`kill -KILL` first.** It works, but you never find out whether the program could have tidied up.
- **Removing the lock file while the old one is still running.** The lock is there to prevent two workers from
  sending the same mail twice. Remove it only when its owner has gone.
- **Not looking into the log.** `nohup … &` always gives you the prompt back, whether the program
  started or ended at once with an error.

Real servers have a **service manager** for this, on most Linux systems `systemd`. It starts programs when
the machine starts, collects their output, and can start them again when they end. Underneath, it does the
same as you did here, with the same signals. The small machine of this course has none, so you were the service
manager today.
