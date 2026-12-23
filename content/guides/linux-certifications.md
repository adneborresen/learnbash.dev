---
title: "Linux certifications: which exam, and how to prepare"
description: "Linux Essentials, LPIC-1, Linux+, LFCS and RHCSA compared: what each exam tests, how long it takes, how long it's valid, and which parts of the course help."
category: Start here
keywords: [linux certification, lpic-1, lpic 101-500, rhcsa, ex200, lfcs, comptia linux+, xk0-006, linux essentials, which linux certification, is a linux certificate worth it, linux exam]
related: [guides/learning-plan, guides/interview-questions, guides/first-hour-on-a-server, guides/how-linux-starts, guides/add-a-disk]
exercises: [traffic-report, disk-full, shared-project]
---

## Do you need one?

To learn Linux: no. To find a first job with servers, a certificate can help you to be invited, above all if you have no
experience to show. In the interview, they'll ask what you can do.

An exam has one more advantage: its list of topics is a plan, made by people who do this work. You can use the list without ever
paying for the exam.

## The five that employers know

As of December 2026, from the pages of those who offer them. Look there before you pay: versions and prices change.

| | Linux Essentials | LPIC-1 | Linux+ | LFCS | RHCSA |
|---|---|---|---|---|---|
| From | LPI | LPI | CompTIA | Linux Foundation | Red Hat |
| For | beginners | administrators | administrators | administrators | administrators |
| Exam | 010-200 | 101-500 and 102-500 | XK0-006 | LFCS | EX200 |
| You | answer questions | answer questions | answer questions and solve some tasks | work on a real system | work on a real system |
| How much | 40 questions, 60 minutes | twice 60 questions, twice 90 minutes | up to 90 questions, 90 minutes | tasks, 2 hours | tasks, about 3 hours |
| Valid for | always | 5 years | 3 years | 2 years | 3 years |
| Distribution | any | any | any | any | Red Hat Enterprise Linux 10 |

The official pages: [Linux Essentials](https://www.lpi.org/our-certifications/linux-essentials-overview/),
[LPIC-1](https://www.lpi.org/our-certifications/lpic-1-overview/), [Linux+](https://www.comptia.org/en/certifications/linux/),
[LFCS](https://training.linuxfoundation.org/certification/linux-foundation-certified-sysadmin-lfcs/) and
[RHCSA](https://www.redhat.com/en/services/training/ex200-red-hat-certified-system-administrator-rhcsa-exam).

We have nothing to do with any of them, and get nothing if you take one.

## Which one?

- **You're new and want a first goal**: Linux Essentials. It asks for the basics, and it never expires. The older version,
  010-160, can still be taken until April 2027. Make sure that your book and your exam have the same number.
- **The companies near you use Red Hat**, or Rocky, Alma or Oracle Linux: RHCSA. You have to do real work in it, so it
  says the most about you, and it's the most difficult of the five.
- **They use Ubuntu, Debian or everything**: LFCS, which is also practical, or LPIC-1, if you prefer questions.
- **A job advertisement names one**: that one. Read ten advertisements from your region before you decide. It's the best hour
  of the whole preparation.

## What this course covers

| Topic | Where to learn it here | Asked in |
|---|---|---|
| files, text, pipes, archives | parts 1 to 4, 10 and 14 | all |
| `grep` and patterns, `sed`, `awk` | parts 2 and 11 | all want `grep` with patterns; `sed` in LPIC-1 and Linux+ |
| variables, settings of the shell | part 5 | all |
| an editor in the terminal | parts 1 and 15 | needed in LFCS and RHCSA; questions about `vi` in LPIC-1 |
| scripts | parts 6 to 9 | all, a little |
| processes and jobs | part 12 | all |
| users, groups, permissions, `sudo` | part 13 | all |
| logs, `cron`, SSH, ports | part 16 | all but Essentials, which only touches on them |
| find out why something doesn't work | part 16, [practice](/practice/#fix) | above all Linux+: 22 % |

In scripts, the course goes much further than any of these exams.

## What you need besides

Our practice machine has no systemd, no second disk and no real network. For these topics, read the page and then do it on
a machine of your own:

- **Services and starting**: [`systemctl`](/commands/systemctl/), [`journalctl`](/commands/journalctl/), [how Linux
  starts](/guides/how-linux-starts/).
- **Disks**: [add a disk](/guides/add-a-disk/), [`fstab`](/guides/fstab/), [swap](/howto/add-swap/), [LVM](/guides/lvm/). LVM is in all of
  them but Essentials.
- **Packages**: [`apt` and `dnf`](/guides/package-managers/). RHCSA also wants Flatpak.
- **Network**: [the basics](/guides/networking-basics/), [`ip`](/commands/ip/), [firewall](/commands/ufw/). Red Hat uses
  [`firewall-cmd`](/commands/firewall-cmd/).
- **[SELinux](/guides/selinux/)**, which decides for each program what it may touch: a large topic in RHCSA, a smaller one in LFCS and Linux+.
- **Containers**: [Docker for people who know the shell](/guides/scripts-in-containers-and-ci/). Linux+ and LFCS ask for them. RHCSA no longer
  does since Red Hat Enterprise Linux 10, so older books have a chapter too many.
- **Ansible, Git, a little Python**: only Linux+.

## A machine to practise on

You need one that you can break. A virtual machine on your computer costs nothing: VirtualBox or GNOME Boxes on a PC, UTM on a Mac.
Make a snapshot when it's fresh. Then you can destroy it and go back within a minute.

- For RHCSA: Rocky Linux or AlmaLinux 10, which are built from the same sources. Red Hat itself has a free subscription for developers.
- For the others: Ubuntu Server or Debian.
- Add two small virtual disks, for partitions and LVM.

## How to prepare

1. **Print the official list of topics.** Mark each line: I can do it, I've heard of it, never seen it.
2. **Learn the red lines first**, each on the machine, not only from the book.
3. **For LFCS and RHCSA, practise against the clock.** Set yourself ten tasks, take two hours, then restart the machine and look whether
   everything still works. That's how it's judged: with RHCSA, whatever is gone after a restart doesn't count.
4. **Learn to find things in `man`.** In the RHCSA exam, there's no internet and you can't bring notes, but the manual pages are
   there. `man -k` searches in them, and most have examples at the end: `man 5 crontab`, `man 5 fstab`.
5. **For exams with questions, do tests under real conditions**, and look up every wrong answer. LPI offers [free
   learning material](https://learning.lpi.org/) for its exams.

Try number 4 now. Which command changes until when a password is valid?

```run
man chage | grep -m 1 'change user password'
```

```output
       chage - change user password expiry information
```

## Usual mistakes

- **Lists of "real exam questions" from the web.** They're forbidden, often wrong, and whoever is caught loses the certificate.
- **Only reading.** You remember an option after typing it ten times, not after reading it once.
- **The book for the old version.** Compare the number of the exam on the cover with the one on the website.
- **All of them, one after another.** One is enough to open the door. After that, a project that you can show is worth more:
  [part 17](/#part-17) has ideas.
