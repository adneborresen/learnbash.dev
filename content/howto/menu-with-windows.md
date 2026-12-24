---
title: How do I show a menu or a yes-no box in the terminal?
description: "With whiptail or dialog: a menu, a question with two buttons, a text field, a password, a list to tick and a progress bar, and how the script gets the answer."
category: Inside a script
keywords: [whiptail, dialog, text user interface, tui, bash menu, arrow keys menu, message box, checklist, progress bar window, yes no dialog, gui for bash script, zenity]
related: [syntax/select, howto/ask-yes-or-no, howto/ask-for-a-password, howto/show-progress, howto/press-any-key, commands/read, syntax/redirect-errors]
exercises: []
---

`whiptail` draws the boxes that you know from the installation of Debian and Ubuntu (`sudo apt install whiptail`, if it's missing; on Fedora
the package is `newt`). Save this as `menu.sh`, and start it with `bash menu.sh`. Typed at the prompt, `exit 1` would close your terminal:

```sh
choice=$(whiptail --title "Shop server" --menu "What do you want to do?" 11 50 3 \
  backup "Save the orders now" \
  logs "Show the last errors" \
  restart "Restart the web server" \
  3>&1 1>&2 2>&3) || exit 1
echo "Chosen: $choice"
```

```
     ┌────────────────┤ Shop server ├─────────────────┐
     │ What do you want to do?                        │
     │                                                │
     │         backup  Save the orders now            │
     │         logs    Show the last errors           │
     │         restart Restart the web server         │
     │                                                │
     │                                                │
     │           <Ok>               <Cancel>          │
     │                                                │
     └────────────────────────────────────────────────┘
```

The arrow keys choose, Tab goes to the buttons, Enter confirms, Esc leaves. After the text come the height, the width, and how many lines of
the list to show, then pairs: the word that the script gets, and the text for people. With `0 0 0`, `whiptail` works out the size itself.

(It isn't on this site's practice machine. We ran everything on Ubuntu 24.04.)

## How the script gets the answer

`whiptail` draws its window on the normal output, and prints the answer on the error output. `$( )` catches only the normal one, so
`3>&1 1>&2 2>&3` [swaps the two](/syntax/redirect-errors/#swap-the-two). Without it, the drawing goes into the variable. The screen stays as it was, and the script seems
to hang.

The [exit status](/syntax/exit-status/) says which button it was:

| Status | Means |
|---|---|
| 0 | Ok or Yes |
| 1 | Cancel or No, and some errors, such as an unknown option |
| 255 | Esc, and other errors |

`|| exit 1` at the end ends the script in both other cases. With `|| choice=""` it could go on.

A menu nearly always leads to a [`case`](/syntax/case/):

```sh
case $choice in
  backup) bash /srv/shop/backup.sh ;;
  logs) journalctl -u nginx -p err -n 20 ;;
  restart) sudo systemctl restart nginx ;;
esac
```

## The other boxes

```sh
# Two buttons. --defaultno puts the mark on the second one, so that Enter deletes nothing.
if whiptail --yesno "Delete the 3 old copies?" 8 45 --yes-button Delete --no-button Keep --defaultno; then
  rm backup-2024-*.tar.gz
fi

# A line of text, with something in it already
name=$(whiptail --inputbox "Name of the customer:" 8 45 "Ada" 3>&1 1>&2 2>&3) || exit 1

# A password: only stars on the screen
password=$(whiptail --passwordbox "Password:" 8 45 3>&1 1>&2 2>&3) || exit 1

# Several to tick with the space bar. "on" is ticked already
picked=$(whiptail --separate-output --checklist "Which shops?" 12 45 3 \
  oslo "Oslo" on  bergen "Bergen" off  paris "Paris" off  3>&1 1>&2 2>&3) || exit 1
while IFS= read -r shop; do
  [[ $shop ]] || continue    # nothing was ticked
  echo "packing $shop"
done <<< "$picked"

# Only a message
whiptail --msgbox "The backup is complete." 8 45
```

With `--separate-output`, each word that was ticked comes on a line of its own. Without it, they come in one line with quotes around them, which
is hard to take apart.

## A list from files

Put the pairs into an [array](/syntax/arrays/) first. The names may contain spaces:

```sh
entries=()
for file in *.sh; do
  entries+=("$file" "$(stat -c %s "$file") bytes")
done
file=$(whiptail --menu "Which file?" 0 0 0 "${entries[@]}" 3>&1 1>&2 2>&3) || exit 1
```

## A progress bar

`--gauge` reads numbers from 0 to 100, one per line:

```sh
files=(photos/*.jpg)
for i in "${!files[@]}"; do
  cp "${files[i]}" /mnt/backup/
  echo $(((i + 1) * 100 / ${#files[@]}))
done | whiptail --gauge "Copying the photos …" 7 45 0
```

Nothing else in the loop may print. A plain one without a window: [How do I show progress?](/howto/show-progress/)

## `dialog`, and real windows

`dialog` has nearly the same options, more kinds of boxes, such as `--calendar` and `--fselect` for files, and colours that you can set. It prints
the answer directly with `--stdout`, so you don't need the swap:

```sh
day=$(dialog --stdout --calendar "Which day?" 0 0 24 12 2026)    # 24/12/2026
```

For windows on a desktop, there's `zenity` (GNOME) and `kdialog` (KDE): `zenity --question --text "Delete it?"`. They don't work over `ssh`.

## Is it worth it?

For a tool that colleagues open once a month: yes. For everything else, take [options](/guides/command-line-options/). A script that asks with
windows can't run in [cron](/guides/cron/) or in another script. Offer both: windows only if there was no option, and if somebody is there
(`[[ -t 0 && -t 1 ]]`).

If you can't be sure that `whiptail` is installed, [`select`](/syntax/select/) is part of Bash and shows a numbered menu.

## Usual mistakes

- **The script ends at once, without a word.** The error message went into the variable, like an answer. To see it, write `|| echo "$choice"` for once
  in the place of `|| exit 1`. It's often one of the next two.
- **`TERM environment variable needs set`** or **`Failed to open terminal`.** Nobody is there: the script runs in cron, or over `ssh` without `-t`.
- **`-5 degrees: unknown option`.** A text that begins with a dash is taken for an option. Write `--` before it: `--msgbox -- "-5 degrees" 8 45`.
- **Nothing appears, and the script seems to hang.** `3>&1 1>&2 2>&3` is missing, or stands outside the `$( )`.
- **The terminal is a mess afterwards**, because something was printed over the window. [Type `reset`](/howto/terminal-shows-garbage/).
