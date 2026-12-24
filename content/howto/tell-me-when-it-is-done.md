---
title: How do I get told when a long command has finished?
description: "When a command ends, let the terminal ring, or send a message to your desktop or your phone. Also for a command that's already running."
category: Inside a script
keywords: [notify when command finishes, notify-send, terminal bell, desktop notification from bash, osascript display notification, ntfy, telegram bot message curl, notify after running command, long running command, alert alias, wait for a process to end, beep]
related: [howto/send-a-message-when-it-fails, howto/measure-the-time, howto/keep-running-after-logout, howto/show-progress, commands/jobs, commands/wait, howto/send-json-with-curl, syntax/exit-status]
exercises: [pause-and-resume, wait-for-it]
setup: |
  printf '#!/bin/bash\nsleep 2\necho "214 photos copied"\n' > backup.sh
  printf '#!/bin/bash\nsleep 1\necho "import: orders.csv is empty" >&2\nexit 3\n' > import.sh
  chmod +x backup.sh import.sh
---

```sh
./backup.sh; printf '\a'                             # rings when it's over
./backup.sh && notify-send "The backup worked"       # a message on a Linux desktop
```

After `;` the second command runs in any case, after `&&` only if the first one succeeded.

`\a` is the bell, a character that makes the terminal ring, blink or mark its tab. It also works over SSH. If you hear nothing, look
for "bell" in the settings of your terminal. In Windows Terminal, the line `"bellStyle": "all"` in the profile also makes the
taskbar flash.

## It's already running

You don't have to stop it.

- **Type the next command now.** Write `printf '\a'` and press Enter, although there's no prompt. Bash reads it when the first
  command has ended. This doesn't work if the program itself reads what you type.
- **Or press Ctrl+Z**, if it's a single command. That pauses it, and you get a prompt. Then type `fg && printf '\a'`. `fg` lets it go
  on, and ends with the exit status of the command, so `&&` and `;` work as above. **Not in a line such as `./backup.sh; ./tidy.sh`:**
  the second command would start at once, before the first one has finished. And a loop ends where you pause it.
- **Or go to another terminal**, and wait for its process:

  ```sh
  tail --pid="$(pgrep -n rsync)" -f /dev/null; printf '\a'
  ```

  `pgrep -n rsync` finds the newest process with this name. `tail` ends when the process does, but can't tell you whether
  it worked. `invalid PID: ''` means that there's no such process. (Linux only. The `tail` of a Mac has no `--pid`.)

## A command that you put in front

This function runs any command, and says how long it took and whether it worked:

```run
tell() {
  local start=$SECONDS status text
  "$@"
  status=$?
  text="finished after $(( SECONDS - start )) s: $*"
  if (( status != 0 )); then text="FAILED ($status), $text"; fi
  echo "$text" >&2
  return "$status"
}
tell ./backup.sh
tell ./import.sh
```

```output
214 photos copied
finished after … s: ./backup.sh
import: orders.csv is empty
FAILED (3), finished after … s: ./import.sh
```

Put it into your [`~/.bashrc`](/guides/startup-files/) to have it in every terminal. The last line passes the exit status on, so
`tell ./backup.sh && ./tidy.sh` does the right thing. For a pipe, start a shell: `tell bash -c 'sort big.txt | uniq > names.txt'`.

Under the line with `echo`, add the one that reaches you:

| Where | Line |
|---|---|
| In the terminal | `printf '\a' >&2` |
| Linux desktop | `notify-send "$text"` |
| Mac | `osascript -e 'on run argv' -e 'display notification (item 1 of argv)' -e 'end run' "$text"` |
| Windows, from WSL | `powershell.exe -c "(New-Object -ComObject WScript.Shell).Popup('Finished', 10)"` |
| Phone | `curl -fsS -m 10 -o /dev/null --data-raw "$text" https://ntfy.sh/YOUR-TOPIC` |

(This practice machine has no desktop. We tried `notify-send` on Ubuntu 26.04 with a virtual screen, and `curl` with an ntfy server of
our own. The lines for Mac and Windows are from documentation.)

- **`notify-send`** is in the package `libnotify-bin`. With `-u critical`, the message usually stays until you click it.
- **From WSL**, the window closes after 10 seconds. Without the 10, your terminal waits until you click on OK.
- **On Ubuntu, there's `alert` already**, in the `~/.bashrc` that every new user gets. `./backup.sh; alert` shows the name of the
  command, with another picture if it failed.
- **On a server, over SSH**, `notify-send` would look for a desktop there. The terminals iTerm2, kitty, Ghostty and WezTerm make a
  message on *your* desktop out of this: `printf '\e]9;%s\a' "Backup finished"`.

## On your phone

[ntfy](https://ntfy.sh) needs no account. Install the app, and choose a name that nobody guesses, such as `ada-` and ten random
characters. Subscribe to this name in the app (ntfy calls it a topic), and send a text to it:

```sh
curl -d "Backup finished" https://ntfy.sh/YOUR-TOPIC
curl -H "Title: Backup" -H "Priority: high" -d "failed" https://ntfy.sh/YOUR-TOPIC
```

**Topics are public.** Everybody who knows the name can read the messages and send some. So no passwords and no names of customers. The
function `tell` sends the whole command: don't use it for a command with a password in it. You can also run the ntfy server yourself.

Chats work in the same way. Each gives you a secret address or token. Treat it
[like a password](/howto/keep-passwords-out-of-scripts/):

```sh
# Telegram: the token comes from @BotFather. Write to your new bot once, or it can't write to you.
# Then https://api.telegram.org/bot$token/getUpdates shows the number of the chat
curl -fsS "https://api.telegram.org/bot$token/sendMessage" \
  -d chat_id="$chat_id" --data-urlencode text="Backup finished"
# Slack, Discord: the address of a webhook. Discord wants "content" instead of "text"
curl -fsS -H 'Content-Type: application/json' -d '{"text":"Backup finished"}' "$webhook"
```

These are from their documentation, not tried here. If the text comes from a variable, let
[`jq` write the JSON](/howto/send-json-with-curl/).

## Usual mistakes

- **`./backup.sh & printf '\a'`** rings at once. `&` doesn't wait. Write `;`, or `wait; printf '\a'` afterwards.
- **`Cannot autolaunch D-Bus without X11 $DISPLAY`**: `notify-send` found no desktop, for example on a server or from cron.
- **The message says that all is well, and it isn't.** After `;`, it comes in any case. Use `&&`, or the function above.
- **A script that runs at night** should report by itself:
  [a message when the script fails](/howto/send-a-message-when-it-fails/).
