---
title: "Teach Bash and Linux with this site"
description: "For teachers, trainers and people who help a colleague: what a class needs, a plan for one lesson, a day or a term, and how to see what people can do."
category: Start here
keywords: [teach bash, teach linux, linux lesson plan, bash workshop, linux classroom, bash exercises for students, bash training, linux course for schools, computer lab without installation, homework]
related: [guides/learning-plan, guides/first-ten-commands, guides/open-a-terminal, guides/bash-or-python, guides/glossary, guides/classic-exercises]
exercises: [look-around, back-on-track, top-visitor]
setup: |
  cat > orders.txt <<'EOF'
  lamp Oslo
  chair Lima
  lamp Lima
  desk Oslo
  lamp Rome
  EOF
---

Use it for your lessons as you like: it costs nothing, and nobody has to ask or sign up. A class needs a browser, and that's all.
Everybody gets a Linux machine of their own, nobody can break anything, and *Reset* repairs what went wrong.

## Before the first lesson

- **Try it on one of the computers of the class**, with their network. The first start loads about 20 MB, once for
  each computer. If a filter blocks unknown sites, `learnbash.dev` is the only address that has to be allowed.
- **Any current browser will do**, also on a Chromebook or a tablet. For writing scripts, people want a real
  keyboard.
- **Progress stays in the browser.** If your computers forget everything when somebody logs off, tell people to save
  [their progress](/progress/) as a file at the end, and to open it next time. The same page has a button that deletes it
  on a shared computer.
- **No account means no names.** Nothing that people type is sent to us, so there's no contract to sign for it.
  [Privacy](/privacy/) says what is counted.
- **Without a reliable connection**, let everybody save the whole site for offline use the day before, on the page
  [Your progress](/progress/). It's about 35 MB.

Learning platforms such as Moodle can link to every page and every exercise. They can't show them in a frame.

## One lesson

For people who have never seen a terminal, in 45 to 60 minutes:

| Minutes | |
|---|---|
| 5 | Show on the big screen what you'd do with the mouse, then the same with `ls`, `cd` and `cp`. Say why: it can be repeated and written down |
| 10 | Everybody solves [the first exercise](/challenges/look-around/). Wait until everybody has the green tick once |
| 25 | On with [part 1](/#part-1), each at their own pace. Go round. The hints help with most questions |
| 10 | Two people show how they solved the same exercise. There's nearly always more than one way |
| 5 | Which command will you use tomorrow? |

Let people type everything themselves. Commands that are pasted aren't learnt.

## A day or a term

A part of the course has about a dozen exercises, and takes most people an hour to an hour and a half.

| You have | Take |
|---|---|
| one day | parts 1, 2 and 4, then the first half of part 6: at the end everybody has written a script |
| ten double lessons | parts 1 to 9, one each. In the last one, a [project](/#part-17) |
| a term for future administrators | parts 1 to 7, 12, 13, 14 and 16, and a [broken machine](/practice/) each week as a warm-up |

If the group is mixed, let everybody answer [a few questions](/start/) first: they say in which part to begin.
Those who finish early find harder exercises in [Practice](/practice/).

## Questions for the big screen

Show a command, let everybody write down what it prints, and only then press Enter. Wrong guesses are the best
part of the lesson. Every page of the reference has a terminal for this, also this one:

```run
echo one   two
echo "one   two"
```

```output
one two
one   two
```

What did the shell do with the spaces? That leads to [quoting](/guides/quoting/).

```run
sort orders.txt | uniq -c | wc -l
cut -d ' ' -f 1 orders.txt | sort | uniq -c | sort -rn | head -n 1
```

```output
5
      3 lamp
```

What does each step of the second line do? Take the last one away, and again, until only the first is left.

```run
cat order.txt > copy.txt; ls copy.txt; wc -c copy.txt
```

```output
cat: order.txt: No such file or directory
copy.txt
0 copy.txt
```

Why is there a file, although `cat` failed? See [redirections](/syntax/redirect-output/).

## Homework, and what people can really do

There's no overview for teachers, because we don't know who your students are. These ways work well without one:

- **A script as a link.** In the [playground](/playground/), *Copy link to this script* gives a link with the
  whole script in it. People send you that, you open it and press *Run*.
- **A script of your own as a task.** It works the other way round as well: write a script with a mistake in it, and
  give everybody the link.
- **A short conversation.** "What does this line do? What happens if the file is empty?" Two minutes with one script
  tell you more than any score.
- **The certificate** after each level is meant to encourage people. It isn't a proof: the solutions are easy to find,
  the source code of this site is public.

Should people use an AI? If you allow it, ask for the explanation instead of the script: they have to say why each
line is there. [Explain a command](/explain/) and [Commands from an AI](/guides/commands-from-an-ai/) help them to
check.

Exercises that every course has, such as factorial and prime numbers, have [solutions here](/guides/classic-exercises/).
For homework, take the ones with a test.

## What people stumble over

- **Nothing appears when a password is typed**, and nothing appears when a command succeeds. Say both in advance.
- **Spaces.** `cd..`, `[$x`, `name = Ada`. Compare the line letter by letter with one that works.
- **"It hangs."** Mostly a program waits for input, for example `cat` without a file name. `Ctrl-C` ends it.
- **Capital letters.** `Photos` and `photos` are two folders.
- **The wrong folder.** `pwd` and `ls` first, then look for other reasons.
- **Fear of breaking something.** Let everybody delete all their files once, and press *Reset*.

Have you found a mistake, or is an exercise unclear to your group? There's a link for it at the bottom of each page.
Reports from a class help us more than any others.
