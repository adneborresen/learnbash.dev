---
title: How do I print text in colour?
description: Print coloured and bold text from a script with tput, and leave the colours out when the output goes to a file, a pipe or cron.
category: Inside a script
keywords: [color output, colored text, bash colors, tput setaf, ansi escape codes, red error message, bold text, green text, NO_COLOR]
related: [commands/echo, commands/printf, syntax/ansi-c-quoting, howto/show-progress, howto/change-the-prompt, guides/fun-in-the-terminal]
exercises: []
---

```sh
if [[ -t 1 ]] && tput setaf 1 > /dev/null 2>&1; then
  red=$(tput setaf 1) green=$(tput setaf 2) bold=$(tput bold) off=$(tput sgr0)
else
  red='' green='' bold='' off=''
fi
echo "${green}all right${off}"
echo "${bold}${red}the disk is full${off}"
```

A terminal changes colour when a program prints certain characters. `tput setaf 2` prints the ones for green,
and `tput sgr0` those that switch everything back. Kept in variables, they can be put into any text.

`[[ -t 1 ]]` is true when the output goes to a terminal. When it goes to a file or a pipe, the variables stay
empty. The same happens in cron, where there's no terminal, and in a terminal without colours.

```run
cat > check.sh <<'END'
#!/bin/bash
set -euo pipefail
if [[ -t 1 ]] && tput setaf 1 > /dev/null 2>&1; then
  red=$(tput setaf 1) green=$(tput setaf 2) off=$(tput sgr0)
else
  red='' green='' off=''
fi
echo "website  ${green}all right${off}"
echo "backup   ${red}missing${off}"
END
bash check.sh
bash check.sh > report.txt
cat -v report.txt
```

```output
website  all right
backup   missing
website  all right
backup   missing
```

The first two lines are coloured. `cat -v` makes invisible characters visible, and shows that there are none in
the file.

## Which colours are there?

| Number | Colour | | Number | Colour |
|---|---|---|---|---|
| 1 | red | | 5 | magenta |
| 2 | green | | 6 | cyan |
| 3 | yellow | | 7 | white |
| 4 | blue | | 0 | black |

`tput setab 1` colours the background. `tput bold` is bold, `tput smul` underlined, `tput rev` swaps text and
background. The exact shade is up to each person's terminal, and white or yellow text can't be read on a white
background. So use colour in addition to words, not instead of them.

## Without tput

Some containers don't have `tput`. The characters are the same in practically every terminal, so you can write
them yourself:

```run
printf '\e[31m%s\e[0m\n' "the disk is full"
printf '\e[31m%s\e[0m\n' "the disk is full" | cat -v
```

```output
the disk is full
^[[31mthe disk is full^[[0m
```

`\e` is the Escape character, 31 is red (30 plus the number from the table), 1 is bold and 0 is off.

## Error messages

They go to the error output, so ask about that one: `[[ -t 2 ]]` instead of `[[ -t 1 ]]`.

## Usual mistakes

- **Everything stays red** after the script. The `off` at the end is missing. `tput sgr0` in the terminal
  repairs it.
- **`\e[31m` appears as text.** `echo` doesn't translate it. Use `printf`, or put the code in a variable with
  `red=$'\e[31m'`. In `sh`, write `\033` instead of `\e`.
- **`^[[31m` in the log.** The script didn't check whether it writes to a terminal.
- **In the prompt**, the codes must stand between `\[` and `\]`, or Bash miscounts the width of the line. See
  [How do I change the prompt?](/howto/change-the-prompt/)
- **Some people don't want colours** and set the variable `NO_COLOR`. To respect that, start the test with
  `[[ -z ${NO_COLOR:-} && -t 1 ]]`.
