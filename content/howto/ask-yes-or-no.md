---
title: How do I ask yes or no in a script?
description: Ask for a confirmation with read before a script does something, with a safe default and a way to skip the question.
category: Inside a script
keywords: [confirm, confirmation prompt, y/n, "are you sure", yes no prompt, ask user, read -p]
related: [commands/read, syntax/if, syntax/case, howto/ask-for-a-password, howto/menu-with-windows]
exercises: [ask-the-user]
---

```sh
read -r -p "Delete the old orders? [y/N] " answer
if [[ $answer == [yY]* ]]; then
  echo "Deleting…"
fi
```

`read` shows the question and waits for a line. `[[ $answer == [yY]* ]]` is true for every answer that begins
with `y` or `Y`. Everything else counts as no, also just Enter. That's what the capital `N` in `[y/N]` tells
people.

## Ask more than once: a function

```run
cat > tidy.sh <<'END'
#!/bin/bash
confirm() {
  local answer
  read -r -p "$1 [y/N] " answer
  [[ $answer == [yY]* ]]
}
if confirm "Delete the old orders?"; then
  echo "Deleting."
else
  echo "Nothing was deleted."
fi
END
echo y | bash tidy.sh
echo no | bash tidy.sh
```

```output
Deleting.
Nothing was deleted.
```

The last command of the function decides: its exit status is what `if` sees. The answers come through a pipe
here. `read -p` shows its question only when a person types at a terminal, so the output doesn't contain it.

## Don't ask when nobody is there

Run by cron, the script has nobody to answer. Offer an option that skips the question. (For other people's programs, see
[how to answer their questions from a script](/howto/answer-questions-automatically/).)

```run
cat > tidy.sh <<'END'
#!/bin/bash
yes=no
[[ ${1:-} == --yes ]] && yes=yes
if [[ $yes == no ]]; then
  read -r -p "Delete the old orders? [y/N] " answer
  [[ $answer == [yY]* ]] || { echo "Nothing was deleted."; exit 1; }
fi
echo "Deleting."
END
bash tidy.sh --yes
bash tidy.sh < /dev/null
```

```output
Deleting.
Nothing was deleted.
```

## Usual mistakes

- **Yes as the default** for something that can't be undone. People press Enter out of habit.
- **A loop that asks until it gets y or n**, started without a person: `read` fails at once, again and again. End
  the loop when `read` fails: `read -r answer || exit 1`.
- **`read -p` in `sh`**: the option belongs to Bash. In a `sh` script, print the question with `printf` first.
