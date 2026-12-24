---
title: "Shell options: `shopt`"
description: Switches for Bash's behaviour, such as patterns that reach into subfolders or ignore upper and lower case.
category: Script options
keywords: [nullglob, globstar, extglob, dotglob, nocasematch, "shopt -s", recursive glob, bash settings, include hidden files]
related: [syntax/glob, commands/set, syntax/for-loop, syntax/strict-mode, guides/startup-files]
exercises: [every-folder-down]
setup: |
  mkdir -p photos/2025 photos/2026/may
  touch photos/shop.jpg photos/.thumbs photos/2025/lamp.jpg photos/2026/may/desk.JPG
---

## Switch an option on or off

`shopt -s` sets an option, `shopt -u` unsets it. With a name alone, it shows the state:

```run
shopt globstar
shopt -s globstar
shopt globstar
```

```output
globstar       	off
globstar       	on
```

The setting holds until this shell or script ends. For every prompt, put the line into `~/.bashrc`. In a script,
write it near the top: a script doesn't get the settings of your prompt.

## Files in all subfolders: `globstar`

With `globstar` on, `**` matches any number of folders, also none:

```run
printf '%s\n' photos/**/*.jpg
```

```output
photos/2025/lamp.jpg
photos/shop.jpg
```

## No match, no loop: `nullglob`

Normally a pattern without a match stays as it is, so a loop runs once with the text `*.png`. With `nullglob`,
the pattern disappears:

```run
for file in photos/*.png; do echo "found: $file"; done
shopt -s nullglob
for file in photos/*.png; do echo "found: $file"; done
shopt -u nullglob
```

```output
found: photos/*.png
```

Switch it on for scripts, not at the prompt: `ls *.png` would list *everything* if there's no such file. With
`failglob` instead, a pattern without a match is an error.

## Capitals and hidden files

`nocaseglob` ignores upper and lower case in file names, `dotglob` includes names that start with a dot:

```run
shopt -s nocaseglob dotglob
printf '%s\n' photos/**/*.jpg
printf '%s\n' photos/*
shopt -u nocaseglob dotglob
```

```output
photos/2025/lamp.jpg
photos/2026/may/desk.JPG
photos/shop.jpg
photos/.thumbs
photos/2025
photos/2026
photos/shop.jpg
```

`nocasematch` does the same for `[[ … == … ]]`, `=~` and `case`:

```run
shopt -s nocasematch
[[ YES == yes ]] && echo "the same"
shopt -u nocasematch
```

```output
the same
```

## More patterns: `extglob`

| Pattern | Matches |
|---|---|
| `!(*.jpg)` | everything except `*.jpg` |
| `*.@(jpg\|png)` | exactly one of the two |
| `+([0-9])` | one or more digits |
| `?(old-)*.txt` | with or without `old-` |

```run
shopt -s extglob
printf '%s\n' photos/!(*.jpg)
```

```output
photos/2025
photos/2026
```

At the prompt it's often on already. In a script, `shopt -s extglob` must stand on a line *before* the first such
pattern, because Bash needs it to read the pattern at all.

## Others worth knowing

| Option | Effect when on |
|---|---|
| `inherit_errexit` | `set -e` also applies inside `$( )` |
| `lastpipe` | in a script, the last command of a pipeline runs in this shell, so a loop there keeps its variables |
| `histappend` | the history file is always added to, never replaced |
| `autocd` | typing the name of a folder is enough to go there |
| `cdspell` | `cd` corrects small typing mistakes |

`shopt` alone lists all of them.

## `shopt` or `set`?

There are two lists, for historical reasons. `errexit`, `nounset`, `pipefail`, `xtrace` and `noclobber` belong to
[`set -o`](/commands/set/), the options on this page to `shopt`. `set -o` alone shows the other list.

## Usual mistakes

- **`shopt: pipefail: invalid shell option name`**: that one is `set -o pipefail`.
- **`shopt: not found`**: the script was started with `sh`. It only exists in Bash.
- **`shopt globstar` to switch it on.** That only shows it. `-s` is needed.
- **`**` without `globstar`** is the same as `*`, and finds only one level.
- **`rm` with a new pattern.** Look first at what it matches: `printf '%s\n' !(*.jpg)`.
