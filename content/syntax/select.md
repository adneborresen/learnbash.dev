---
title: "Menus: `select … in …; do … done`"
description: Shows a numbered menu in the terminal and runs commands for what the person has chosen.
category: Loops and functions
keywords: [menu, choose from a list, numbered list, user choice, interactive script, PS3, pick an option]
related: [syntax/case, commands/read, syntax/while-loop, syntax/break-continue, syntax/arrays, howto/menu-with-windows]
exercises: []
setup: |
  cat > deploy.sh <<'EOF'
  #!/bin/bash
  PS3="Which server? "
  select server in web01 web02 db01 quit; do
    case $server in
      "")   echo "$REPLY isn't on the list" ;;
      quit) break ;;
      *)    echo "restarting $server"; break ;;
    esac
  done
  EOF
---

## A complete example

```run
cat deploy.sh
```

```output
#!/bin/bash
PS3="Which server? "
select server in web01 web02 db01 quit; do
  case $server in
    "")   echo "$REPLY isn't on the list" ;;
    quit) break ;;
    *)    echo "restarting $server"; break ;;
  esac
done
```

`select` prints the words after `in` as a numbered list, shows the question in `PS3`, and waits for a number. Try
it with `bash deploy.sh`. Here, the answer comes from a [here-string](/syntax/here-string/), as if somebody had
typed 2:

```run
bash deploy.sh <<< 2
```

```output
1) web01
2) web02
3) db01
4) quit
Which server? restarting web02
```

## How it works

- `server` contains the word that belongs to the number. For any other input it's empty.
- `REPLY` contains what was really typed.
- `select` is a loop: after each round it asks again, until `break` ends it. Pressing Enter alone shows the
  list again. Ctrl+D ends it too.

```run
printf '%s\n' 7 1 | bash deploy.sh
```

```output
1) web01
2) web02
3) db01
4) quit
Which server? 7 isn't on the list
Which server? restarting web01
```

## Choose a file

The list can come from anywhere, as in a [`for` loop](/syntax/for-loop/):

```sh
PS3="Open which log? "
select file in logs/*.log; do
  [[ -n $file ]] && less "$file"
  break
done
```

For an array, write `select name in "${names[@]}"`.

## Good to know

- Without `PS3`, the question is `#? `.
- The menu and the question go to the error output, so `choice=$(bash menu.sh)` catches only the answer.
- With many entries, the list gets several columns.
- For a plain yes or no, [`read -p`](/commands/read/) is shorter.
- A script that runs by itself, for example from cron, has nobody to answer. Let it take the choice as an
  argument too.

A menu in a window, with arrow keys: [`whiptail`](/howto/menu-with-windows/).

## Usual mistakes

- **No `break`.** The menu asks again and again.
- **Only looking at the variable.** After a wrong number it's empty, and the script goes on with nothing. Check
  it, as `""` does in the example.
- **People type the word instead of the number.** That counts as wrong input. Look at `$REPLY` if you want to
  accept both.
- **`select` in `sh`** doesn't exist. The script needs `#!/bin/bash`.
