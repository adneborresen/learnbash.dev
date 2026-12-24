---
id: lost-changes
title: My settings don't stick
kind: fix
level: Hard
topics: [files, robust scripts]
check: state
---

## Task

The shop reads its settings from `~/shop/settings.conf`. Dana writes:

> From today, shipping is free from 40 instead of 60. So I opened `~/shop/settings.conf`, changed
> `free_shipping_from` and saved. It was right, I looked twice! A minute later it said 60 again. I've
> done it four times now. The prices that Kim changes and the exchange rates do arrive in that file,
> so why don't my changes?

Repair it. In the end:

- `~/shop/settings.conf` says `free_shipping_from=40`, and it still does tomorrow,
- all other settings are as before,
- changes from others, such as new exchange rates, arrive in the file by themselves as they do now,
- everything that runs by itself on this machine still runs.

After a change, give it a minute, or find out how to make it happen at once.

## Hint 1

Something writes that file again and again. First find out which file it really is: look at it with
`ls -l`. Then look for what runs every minute.

## Hint 2

`crontab -l` names a script. Read it: it makes the file from several others, so your change belongs in
one of those. `grep -n free_shipping_from ~/settings.d/*` shows two places. The comment in the script
says which of them counts.

## Explanation

When a change disappears, ask who else writes the file.

```sh
ls -l ~/shop/settings.conf     # -> ../.local/share/shop/settings.conf
crontab -l                     # * * * * *  $HOME/bin/collect-settings
cat ~/bin/collect-settings
```

The file is a **link** to another one, and that one is the result of a script. Every minute it is
made anew from the files in `~/settings.d`. A change in the result lasts until the next run. The
change has to go into the source:

```sh
grep -n free_shipping_from ~/settings.d/*
```

```
/home/learner/settings.d/10-shop.conf:5:free_shipping_from=50
/home/learner/settings.d/80-christmas.conf:3:free_shipping_from=60
```

The script says that the last value counts, so it is the one in `80-christmas.conf`. That also
explains the 60: Dana's own file, `10-shop.conf`, says 50. Change it there to 40, run the script once, and the
result is right at once and after every later run:

```sh
nano ~/settings.d/80-christmas.conf
~/bin/collect-settings
```

You can also remove the line there and write 40 into `10-shop.conf`. That is better in the long run,
because after Christmas somebody will delete the other file.

Usual mistakes:

- **Changing only `10-shop.conf`.** It is a source, but a later file overrules it.
- **`sed -i` on `~/shop/settings.conf`.** It writes a new file and puts it in the place of the link. Then
  your value stays, and so does everything else: no price and no rate will ever arrive again.
  Nobody notices that until much later.
- **Switching off the job.** Then your value stays too, and no change from anybody arrives any more.

Many files under `/etc` are made this way, on every server. A good script says so in the first
line of the result: "Made by collect-settings. Changes here will be lost." Here that line was
missing, and adding it would save the next person an hour.
