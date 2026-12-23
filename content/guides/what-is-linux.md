---
title: What is Linux?
description: "Linux explained from the beginning: what a kernel and a distribution are, where Linux runs, which one to take first, and how to try it without risk."
category: Start here
keywords: [what is linux used for, linux for beginners, linux explained, ubuntu or debian or fedora, linux vs windows, linux kernel, try linux without installing, live usb, is linux free, why learn linux, which linux distro should i use, linux distributions for beginners]
related: [guides/open-a-terminal, guides/first-ten-commands, guides/terminal-shell-bash, guides/from-windows, guides/learning-plan, guides/install-linux]
exercises: [look-around, where-things-live]
setup: |
  mkdir invoices
  for n in {001..120}; do
    state=paid
    case $n in 017|058|103) state=overdue ;; esac
    printf 'Invoice 2026-%s\nStatus: %s\n' "$n" "$state" > "invoices/2026-$n.txt"
  done
---

Linux is an operating system, as Windows and macOS are: the software between the machine and the programs you use. An operating
system starts the computer, shares out memory and processor time, reads and writes the disks, talks to the network, and keeps
users apart from each other.

Linux costs nothing, and anybody may read how it works, change it and pass it on.

## The kernel and the rest

Strictly speaking, Linux is only the innermost part, the *kernel*. A student in Helsinki, Linus Torvalds, published the first
version in 1991. Today thousands of people work on it, many of them paid by companies that need it.

A kernel alone can't do much for you. You also need a program that takes your commands (a
[shell](/guides/terminal-shell-bash/)), tools to copy and search files, a way to install more, and perhaps windows and a
browser. Many of these tools come from other projects, above all from one called GNU.

Somebody has to put all this together, test it, and deliver updates. The result is a *distribution*, or *distro*: Ubuntu, Debian
and Fedora are three of them. When people say "I use Linux", they mean a distribution.

This page has a Linux machine too. It runs inside your browser. Press Run, and it tells you its kernel and its distribution:

```run
uname -s
grep PRETTY_NAME /etc/os-release
```

```output
Linux
PRETTY_NAME="Alpine Linux v3.…"
```

## Where it runs

You've probably used it today without noticing:

- **On phones.** Android is built on the Linux kernel, although nothing else in it looks like the Linux of this page.
- **Behind websites and apps.** Most servers run Linux, and so do most machines you can rent from a cloud provider.
- **In devices**: routers, television sets, cars, and small computers such as the Raspberry Pi.
- **In supercomputers**: the fastest ones in the world all use it.
- **On some desks.** On ordinary PCs and laptops it's a minority. There, Windows and macOS are far ahead.

That's why you meet it at work even if your own computer runs something else. A website, a database or an analysis of data
often ends up on a Linux server.

## Free, and who pays for it

"Free" means two things here. You don't pay, and you may do with it what you like: use it at work, look inside, change
it, give it to others. The licence of the kernel asks something of those who pass it on: whoever gets it may have the source,
with their changes, under the same licence.

Companies earn money around it. They sell support, rent out servers, or build devices, and pay people to improve
what they depend on. Some distributions are made by a company, others by volunteers.

## Four names you'll hear

| Distribution | In one sentence |
|---|---|
| Ubuntu | Made by the company Canonical on the basis of Debian; common on servers and desktops, and many instructions on the web are written for it |
| Debian | Made by volunteers, known for changing little and running for years; many others are built on it |
| Fedora | Has new versions of everything early; Red Hat Enterprise Linux, which many large companies use, is developed from it |
| Alpine | Very small, so it's popular in containers; this site's machine runs it |

There are hundreds more. They differ less than their fans say: the kernel is the same, and so are the folders and most
commands. What differs is [how you install programs](/guides/package-managers/), how new they are, and how long a version gets
updates.

**Which one first?** Ubuntu. When something doesn't work, somebody has asked about it before. Take a version with the letters LTS
in its name: it gets updates for years. If you want a desktop and come from Windows, Linux Mint feels more familiar, and inside
it's nearly an Ubuntu. If a school or a company gives you a machine with something else on it, use that. What you learn carries
over.

## With windows, or without

On Linux, the desktop with its windows and icons is only another program, and you can leave it out. Servers have none: nobody
sits in front of them. You connect [over the network](/commands/ssh/) and type. That's the reason why Linux and the terminal
are so often named together.

On a PC you'll want the desktop. Browsers, mail, office programs, players and editors for pictures are all there. Before you
switch, know what isn't:

- Programs made only for Windows or macOS, such as Microsoft Office and Photoshop, don't run, or only with detours. Look for a
  replacement first, or a version that runs in the browser.
- Many Windows games work, but some with protection against cheating refuse to.
- Most hardware works at once. If something doesn't, it's often a fingerprint reader, a printer or a very new laptop.

## Try it without risk

From the smallest step to the largest:

| Way | What it takes | Risk |
|---|---|---|
| This site | A browser. Press Run, or open the [playground](/playground/) | None: after a reload, everything is as before |
| [WSL](/guides/open-a-terminal/#windows), Linux inside Windows | Windows 10 or 11 and one command. You get a real Ubuntu, without its own desktop | Small. It can reach your Windows files, so be careful with `rm` there |
| [A virtual machine](/guides/install-linux/#in-a-virtual-machine) | A program such as VirtualBox, or UTM on a Mac, and some disk space | None for the rest of your computer |
| [A live USB stick](/guides/install-linux/#write-the-usb-stick) | An empty stick. The computer starts from it, and you choose "Try" | None, as long as you don't choose "Install". What was on the stick is erased |
| A small server | A few euros a month | It's on the internet, so [protect it](/guides/first-hour-on-a-server/) in the first hour |
| [Installing it](/guides/install-linux/#install-it) | An old computer, or space next to Windows | The installer can erase the disk. Copy your files somewhere else first |

If you want to learn the commands, the first two are enough for months.

## Why the terminal is worth it

You can use a Linux desktop for years and never open a terminal. But if you work with servers, data or software, it pays off, and
sooner than most people expect:

- **It's the same everywhere.** Menus differ between distributions and change with each version. Commands from thirty years ago still
  work, on a laptop as on a server.
- **It repeats things for you.** Here are 120 invoices. Which ones are overdue?

```run
ls invoices | wc -l
grep -l overdue invoices/*
```

```output
120
invoices/2026-017.txt
invoices/2026-058.txt
invoices/2026-103.txt
```

- **What you've typed once can be saved.** Put the lines into a file, and you have a [script](/guides/script-template/) that does
  it again every Monday.
- **Help is easier to give.** "Type this line" is shorter than a description of six windows.

It has a price. For the first weeks you're slower than with the mouse, and some commands don't ask before they delete. That's what a
practice machine is for.

## What people get wrong

- **"Linux is only for programmers."** For a browser, mail and texts, it isn't harder than others. The part that takes learning is
  the terminal, and that's also true on a Mac.
- **"Linux is safe by itself."** Programs come from a trusted source and work with few rights, which helps. But every server on the
  internet is attacked by automatic programs all day long. Updates and good passwords or keys matter here as well.
- **"Linux is Unix."** It was modelled on Unix, an older system, and works the same way, but was written anew. macOS does descend
  from Unix, so many [commands are the same there](/guides/linux-and-macos/).
- **"I have to choose the right distribution."** You can change later. Begin with one, and spend the time on learning.

Next: [open a terminal](/guides/open-a-terminal/) on your own computer, or type [the first ten
commands](/guides/first-ten-commands/) right here.
