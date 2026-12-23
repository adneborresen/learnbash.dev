---
title: Fun in the terminal
description: "A penguin, snow and dice in a few lines of Bash that run right here, a steam train, falling letters and small games to install, and games that teach you Linux."
category: Start here
keywords: [cowsay, figlet, cmatrix, sl command, steam locomotive, lolcat, fortune, ascii art, terminal games, funny linux commands and jokes, bandit overthewire, advent of code]
related: [guides/project-ideas, howto/print-in-colour, syntax/random, commands/tput, errors/cannot-fork, guides/learning-plan, howto/show-progress]
exercises: [guess-the-number, tic-tac-toe, caesar, fizzbuzz]
---

The first examples are plain Bash. Press *Run* and they play in the terminal on this page. Below are the
[programs to install](#programs-to-install) and the [games that teach you something](#games-that-teach-you-something).

## A penguin that says what you want

```run
penguin() {
  local text=$*
  local line=${text//?/-}
  printf ' --%s\n< %s >\n --%s\n' "$line" "$text" "$line"
  cat <<'END'
    \   .--.
     \ |o_o |
       |:_/ |
      //   \ \
     (|     | )
    /'\_   _/`\
    \___)=(___/
END
}
penguin Good morning
```

```output
 --------------
< Good morning >
 --------------
    \   .--.
     \ |o_o |
       |:_/ |
      //   \ \
     (|     | )
    /'\_   _/`\
    \___)=(___/
```

`${text//?/-}` [replaces](/syntax/string-operations/) every character by a dash, so the bubble is always as wide as the text. Try
`penguin` with a text of your own.

## Snow

```run
snow() (
  trap 'printf "\e[?25h\e[?1049l"' EXIT
  width=${COLUMNS:-80}
  printf '\e[?1049h\e[?25l'
  for ((i = 0; i < 80; i++)); do
    printf '\e[H\e[L'
    printf '\e[%dG%s' $((RANDOM % width + 1)) '*' $((RANDOM % width + 1)) .
    sleep 0.1
  done
)
snow
```

It snows for eight seconds, then your terminal is as it was before. All of it is done with
[characters that steer the terminal](/howto/print-in-colour/):

| Characters | What they do |
|---|---|
| `\e[?1049h`, `\e[?1049l` | Open an empty second screen, and go back to the first |
| `\e[?25l`, `\e[?25h` | Hide the cursor, and show it again |
| `\e[H` | Go to the upper left corner |
| `\e[L` | Insert an empty line. Everything else moves down, and that's how the snow falls |
| `\e[20G` | Go to column 20 of this line |

The [`trap`](/commands/trap/) cleans up at the end, also when you press Ctrl+C in the middle. For that, the function has round brackets
instead of curly ones: it runs in a [subshell](/syntax/subshell/), and the trap belongs only to it.

## Dice, and a friendly word

```run
dice=(⚀ ⚁ ⚂ ⚃ ⚄ ⚅)
echo "${dice[RANDOM % 6]} ${dice[RANDOM % 6]}"
```

```output
…
```

```run
nice=("Your scripts are a joy to read."
  "You found that bug faster than anyone."
  "Even your typing mistakes look tidy.")
echo "${nice[RANDOM % ${#nice[@]}]}"
```

```output
…
```

How it picks one: [Random numbers](/syntax/random/). With the second one in your [`~/.bashrc`](/guides/startup-files/), every new
terminal says something kind.

## All colours

```run
for ((i = 0; i < 256; i++)); do
  printf '\e[48;5;%dm%4d\e[0m' "$i" "$i"
  if ((i % 16 == 15)); then echo; fi
done
```

```output
   0   1   2   3   4   5   6   7   8   9  10  11  12  13  14  15
...
 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255
```

## A story, letter by letter

```run
text="It was a dark night, and the server was up."
for ((i = 0; i < ${#text}; i++)); do
  printf '%s' "${text:i:1}"
  sleep 0.05
done; echo
```

```output
It was a dark night, and the server was up.
```

## Programs to install

They aren't on this site's machine. We ran them on Ubuntu 24.04 and 26.04, where they all have a package:

| Package | Type | What happens |
|---|---|---|
| `cowsay` | `cowsay "The backup is done"` | A cow says it. `cowsay -l` lists other animals, `-f tux` takes the penguin |
| `fortune-mod` | `fortune` | A saying or a riddle. `fortune -s` takes only short ones. The package `fortunes` has many more |
| `figlet` | `figlet "Open today"` | Large letters |
| `toilet` | `toilet -f future Closed` | Large letters as well, with more styles and with colours: `--filter metal` |
| `lolcat` | `figlet Hello \| lolcat` | Colours any output like a rainbow |
| `sl` | `sl` | A steam train, for people who mistype `ls` |
| `cmatrix` | `cmatrix` | Falling green letters as in the film. `q` ends it |
| `cbonsai` | `cbonsai -l` | A small tree grows while you watch, a different one each time. Any key ends it |

```sh
sudo apt install cowsay fortune-mod figlet toilet lolcat sl cmatrix cbonsai
```

```
$ cowsay "The backup is done"
 ____________________
< The backup is done >
 --------------------
        \   ^__^
         \  (oo)\_______
            (__)\       )\/\
                ||----w |
                ||     ||
$ figlet "Open today"
  ___                     _            _
 / _ \ _ __   ___ _ __   | |_ ___   __| | __ _ _   _
| | | | '_ \ / _ \ '_ \  | __/ _ \ / _` |/ _` | | | |
| |_| | |_) |  __/ | | | | || (_) | (_| | (_| | |_| |
 \___/| .__/ \___|_| |_|  \__\___/ \__,_|\__,_|\__, |
      |_|                                      |___/
$ toilet -f future Closed
┏━╸╻  ┏━┓┏━┓┏━╸╺┳┓
┃  ┃  ┃ ┃┗━┓┣╸  ┃┃
┗━╸┗━╸┗━┛┗━┛┗━╸╺┻┛
```

`fortune | cowsay` puts two of them together: that's a [pipe](/syntax/pipe/). `sl` doesn't stop with Ctrl+C. The train leaves the
station when it has passed.

`asciiquarium`, a fish tank that many lists mention, has no package in these versions of Ubuntu.

### Small games

Tetris is called `bastet` here, and gives you the piece that you need least. `ninvaders` is Space Invaders, `nsnake` is Snake, in
`moon-buggy` you jump over craters, and `2048` moves numbers together. Each is a package with the same name. `bsdgames` brings more than
twenty old ones from Unix, such as `robots`, `worm` and `battlestar`. You leave them with Ctrl+C. Some ask once more: type `y`
and press Enter.

## What a joke never does

There are "funny" commands that delete everything (`rm` with a few letters after it), overwrite a disk (`dd`, or `>` in front of a
name in `/dev`) or stop the machine with [endless copies of themselves](/errors/cannot-fork/). They're often written so that you can't read
them: as a row of brackets and colons, or as a long word that goes through `base64 -d | bash`.

- **Never paste a command that you don't understand**, however many people laughed about it. [Explain a command](/explain/) shows what
  each part does.
- **Never as root.** Nothing on this page needs `sudo`, except to install a package.
- **Try it here first.** This site's machine is only in your browser. Whatever breaks, *Start over* brings it back.
- **On other people's computers**, change nothing, not even an alias. A colleague who types `ls` in an emergency doesn't want a train.

## Games that teach you something

- **Here:** [Practice](/practice/) has puzzles and broken machines, and a test tells you whether you've solved them. Try
  [Noughts and crosses](/practice/tic-tac-toe/), [A secret message](/practice/caesar/) or [Guess the number](/challenges/guess-the-number/).
- **[Bandit](https://overthewire.org/wargames/bandit/)** by OverTheWire is made for complete beginners. You log in to their server with
  [`ssh`](/commands/ssh/) and look for a password. It opens the next level. Write each one down: the site doesn't remember where you were.
- **[Advent of Code](https://adventofcode.com)** has a small programming puzzle every day from 1 to 12 December, and all those of
  earlier years. You can use any language. Many of the easy ones can be solved with [`awk`](/guides/awk-step-by-step/), `sort` and
  `grep`.
- **[Project ideas](/guides/project-ideas/):** write a game of your own, for example Snake.

(What we say about Bandit and Advent of Code comes from their websites. We haven't tested their servers.)

## Usual mistakes

- **`cowsay: command not found`**, although it's installed. The games are in `/usr/games`, which isn't in the search path of `sudo` and of
  some scripts. Type `/usr/games/cowsay`.
- **The terminal is strange after a game**, without a cursor or with wrong letters: [type `reset`](/howto/terminal-shows-garbage/).
- **`!` in a text.** `cowsay "Done!!"` puts in your last command. Use single quotes: `cowsay 'Done!!'`. See [event not
  found](/errors/event-not-found/).
