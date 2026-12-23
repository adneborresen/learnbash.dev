---
title: "How to learn Bash and Linux: a plan"
description: "What to learn in which order for three goals: use the terminal at work, write scripts, or run servers. With hours, ways to practise, and what comes after."
category: Start here
keywords: [learn bash, learn linux, bash roadmap, how long does it take to learn linux, bash course, linux for beginners, learn shell scripting, how to practise bash, linux sysadmin path, linux for devops, linux for developers, bash for data science]
related: [guides/project-ideas, guides/what-is-linux, guides/first-ten-commands, guides/open-a-terminal, guides/linux-certifications, guides/for-teachers, guides/commands-from-an-ai, guides/your-first-script]
exercises: [look-around, save-your-commands, where-things-live]
---

You don't learn Linux as a whole, and nobody knows all of it. You learn enough for what you want to do. So begin with
the goal:

| I want to | Learn | Hours, from zero |
|---|---|---|
| use the terminal at work or in my studies | parts 1 to 5 of the course | 8 to 12 |
| write scripts that others can rely on | parts 1 to 11 | 30 to 45 |
| look after servers | parts 1 to 9 and 12 to 16 | 35 to 50 |

The hours are estimates, not measurements. A part has about a dozen short exercises and is meant to take an hour. We've
added time for repeating, for reading, and for the days on which nothing works. If you've programmed before, you'll be
quicker. If a terminal is new to you, take the larger number and don't worry about it.

Half an hour a day beats four hours on Sunday. At that pace, with free weekends, the first goal takes three to five
weeks, each of the others three to five months.

## Where to begin

If you've never used a terminal: with [the first ten commands](/guides/first-ten-commands/), then
[part 1](/#part-1). You need nothing but this website. A Linux machine starts in your browser, and you can't damage
anything with it.

If you know some of it already, [a few questions](/start/) tell you which part to start with. Better one part too
early than one too late: the first exercises of a part are quick if you know them.

Get [a terminal of your own](/guides/open-a-terminal/) in the first week as well. What you learn sticks when you use it on
your own files.

## Goal 1: use the terminal

For everybody whose studies or job come with a command line: data, web development, science, support.

1. [Part 1](/#part-1): move around, read, copy, rename and delete files.
2. [Part 2](/#part-2): search in files, count, and connect commands with [pipes](/syntax/pipe/).
3. [Part 3](/#part-3): get what you need out of tables and exports.
4. [Part 4](/#part-4): where output and error messages go.
5. [Part 5](/#part-5): variables, quotes, your own short commands, manual pages.

Along the way, read [the folders of Linux](/guides/linux-folders/), [quoting](/guides/quoting/) and
[how to get help](/guides/get-help/). If you log in to other machines, add
[SSH keys](/guides/ssh-keys/).

**You're there when** you can do these without looking anything up, or with one look at a manual page:

- find a file by its name somewhere in your home folder, and a word in a folder full of logs
- say which three values appear most often in a column
- explain what `2>&1` does, and why `"$file"` has quotes

Many people stop here for good, and that's fine. This much already saves you time every day.

## Goal 2: write scripts

First goal 1. Then:

1. [Part 6](/#part-6): scripts with arguments, decisions and an exit status.
2. [Part 7](/#part-7): loops and functions.
3. [Part 8](/#part-8): text, numbers and lists inside Bash.
4. [Part 9](/#part-9): what makes a script safe. It's tempting to skip this one, and it's the one that matters most
   at work.
5. [Part 10](/#part-10) and [part 11](/#part-11): many files, `sed` and `awk`.

Read [the pitfalls](/guides/pitfalls/) after part 7 and again after part 9: the second time you'll recognise your own
scripts. Start each new one from [the template](/guides/script-template/), and let
[ShellCheck](https://www.shellcheck.net) read all of them, from the first day on.

**You're there when** a script of yours stops with a clear message if a file is missing, copes with a space in a file name,
can be started twice without harm, and a colleague uses it without asking you how.

## Goal 3: run servers

Goal 1, then [part 6](/#part-6) and [part 7](/#part-7), because no server gets by without a small script. After that:

1. [Part 12](/#part-12): processes. What runs, and how to stop it properly.
2. [Part 13](/#part-13): users and permissions.
3. [Part 14](/#part-14): disk space, archives, copies.
4. [Part 15](/#part-15): enough `vi` to change a setting.
5. [Part 16](/#part-16): logs, schedules, ports, web requests and SSH.
6. [Part 8](/#part-8) and [part 9](/#part-9), before your scripts run at night without you.

Here and there, an exercise in these parts uses something from parts 9 to 11, such as `trap` or `awk -F`. The pages
of the [reference](/reference/) are enough for that.

The course can't show you everything here: the practice machine has no internet and no `systemd`. Read these, and try
them on a real server: [your first hour on a server](/guides/first-hour-on-a-server/), [networking
basics](/guides/networking-basics/), [install software](/guides/package-managers/), [a script as a
service](/guides/run-a-script-as-a-service/) and [backups](/guides/backups/).

**You're there when** you can set up a server from nothing, somebody else can log in with a key and not with a
password, you've restored a file from your own backup, and "the website is down" makes you type instead of guess.

## What does my job need?

| You work with | From the course | Read above all |
|---|---|---|
| Software, websites | parts 1 to 7 and 9 | [where commands come from](/guides/where-commands-come-from/), [`make`](/commands/make/), [Docker](/guides/docker-basics/), [scripts in containers and CI](/guides/scripts-in-containers-and-ci/), [web APIs](/guides/use-a-web-api/) |
| Data | parts 1 to 5, 8, 10 and 11 | [regular expressions](/guides/regular-expressions/), [`awk`](/guides/awk-step-by-step/), [`jq`](/guides/jq-step-by-step/), [CSV and JSON](/guides/read-csv-and-json/) |
| Science, on a shared cluster | parts 1 to 7 | [SSH keys](/guides/ssh-keys/), [`rsync`](/commands/rsync/), [`tmux`](/commands/tmux/), [several things at once](/guides/parallel/) |
| Support, testing | parts 1 to 5, 12 and 16 | [read logs](/guides/read-logs/), [the website is down](/guides/website-is-down/), [`curl`](/commands/curl/) |
| DevOps, cloud | goals 2 and 3 | [web APIs](/guides/use-a-web-api/), [a script as a service](/guides/run-a-script-as-a-service/), [secure scripts](/guides/secure-scripts/), [interview questions](/guides/interview-questions/) |
| Security | goal 3, and part 11 | [permissions](/guides/permissions/), [networking basics](/guides/networking-basics/), [`ss`](/commands/ss/), [`tcpdump`](/commands/tcpdump/), [secure scripts](/guides/secure-scripts/) |

An employer may ask for a certificate as well. [Linux certifications](/guides/linux-certifications/) says which ones there are, and whether
you need one.

## How to practise so that it sticks

- **Type, don't paste.** Your fingers learn as well, and you notice every character. [Tab and the
  history](/guides/keyboard-shortcuts/) do the tedious part.
- **Guess before you press Enter.** Say what will appear. When you're wrong, you've found the thing to learn.
- **Try first, then look at a hint.** Ten minutes of searching aren't lost. After ten minutes, take the hint: it isn't
  cheating either.
- **Come back after a few days.** What you did once is gone in a week. The [quiz](/quiz/) asks the same question again
  after a day, then after three, then after a week. And the last exercise of each part is a review without anything
  new.
- **Do one real thing a week in the terminal** that you'd otherwise do with the mouse: rename the photos, tidy the
  downloads, find out what fills the disk. Slower at first, and it's the step at which most people really learn it.
- **Repair things.** Some [practice exercises](/practice/#fix) are broken scripts and servers: you get the symptom and no
  explanation, as in real life.
- **Keep your own list.** Write down each command that solved a real problem, with a word on what it does:

```run
cat >> ~/commands.txt <<'END'
find . -type f -size +10M          # files larger than 10 MB
sort f | uniq -c | sort -rn        # what appears most often
END
grep larger ~/commands.txt
```

```output
find . -type f -size +10M          # files larger than 10 MB
```

After three months, that file is worth more to you than any cheat sheet, [ours](/guides/cheat-sheet/) included.

## What you can leave out for now

- **All the options.** You need five of the sixty that `ls` has. Know where to look up the rest.
- **The perfect distribution.** Take Ubuntu or Debian if nobody tells you otherwise. What you learn here works on all
  of them.
- **Vim as your main editor.** [Enough to get out and change a line](/guides/vim-basics/) is plenty.
- **Clever one-liners.** If you can't read it tomorrow, write it in three lines.

## When you get stuck

There's a dip, usually around quoting, or when scripts get longer than a screen. Commands that you copied before now
have to be understood. That's normal, and it passes. Three things help: `bash -x script.sh` shows [what really
runs](/guides/debug-a-script/), the [explainer](/explain/) takes a line apart, and [how Bash reads a
line](/guides/how-bash-reads-a-line/) explains nearly all surprises at once.

## After this site

- **Your own scripts.** Automate something that annoys you, and use it for a month. You'll change it five times, and
  learn more from that than from any exercise. [Part 17](/#part-17) has eight projects as a beginning, and here are
  [ideas for more](/guides/project-ideas/).
- **The manual pages.** `man bash` is long and dry, and it's the final answer. After part 9 you can read it. Try one
  section at a time, such as EXPANSION. The [Bash manual](https://www.gnu.org/software/bash/manual/) on the web has
  the same content with links.
- **Greg's Wiki**, above all its [BashFAQ](https://mywiki.wooledge.org/BashFAQ) and
  [BashPitfalls](https://mywiki.wooledge.org/BashPitfalls): how experienced people do things right, and why the obvious
  way is wrong.
- **[ShellCheck](https://www.shellcheck.net)**: each of its messages has a page that explains the problem. Read them,
  instead of only repairing the line.
- **[The Linux Command Line](https://linuxcommand.org/tlcl.php)** by William Shotts, a good book, free to download, if
  you like to read things in order.
- **A small server of your own.** Rent the smallest one for a few euros a month, or take an old computer. Put a
  website on it, let it make backups, look at its logs. Then delete it and set it up again. The second time takes a
  tenth of the first, and that's when you know it.
- **Other people's questions.** Answer one in a forum or at work now and then. You find out what you haven't understood
  yourself.
- **Another language.** When a script needs nested data or grows past a few hundred lines, that's not a failure of yours.
  [Bash or Python?](/guides/bash-or-python/) says where the border is.
