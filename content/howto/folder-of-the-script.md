---
title: How do I get the folder of my script?
description: Find the folder a Bash script is in, so that it can use the files next to it, wherever it's started from.
category: Inside a script
keywords: [script directory, directory of the script, path of the script, current script path, dirname "$0", BASH_SOURCE, SCRIPT_DIR, relative path in script, script name]
related: [commands/dirname, commands/cd, guides/where-commands-come-from, commands/realpath]
exercises: [run-the-helper]
setup: |
  mkdir -p shop
  printf 'bookend\ndesk lamp\n' > shop/items.txt
---

```sh
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
```

Put this line near the top of the script. After it, `$here` is the full path of the folder the script is in,
and `"$here/items.txt"` is a file next to the script:

```run
cat > shop/count.sh <<'END'
#!/bin/bash
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
echo "The script is in $here."
wc -l < "$here/items.txt"
END
bash shop/count.sh
```

```output
The script is in /home/learner/shop.
2
```

## Why not just `items.txt`?

A name without a folder means "in the folder where the person is who started the script", not "next to the
script". From another folder, or from cron, the script wouldn't find its file.

- `${BASH_SOURCE[0]}` is the path the script was started with, here `shop/count.sh`.
- `dirname` cuts off the file name: `shop`.
- `cd … && pwd` turns that into a full path. It happens inside `$( )`, so the script itself stays where it is.

If you want only the name of the script, for example for a message, write `${0##*/}`. In `shop/count.sh`, that is `count.sh`.

## If the script is started through a link

When `/usr/local/bin/count` is a link to the script, the line above gives `/usr/local/bin`. `realpath` follows
the link to the real file:

```run
ln -s ~/shop/count.sh ~/count
cat > shop/where.sh <<'END'
#!/bin/bash
echo "$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
END
ln -s ~/shop/where.sh ~/where
bash ~/count 2>&1 | head -n 1
bash ~/where
```

```output
The script is in /home/learner.
/home/learner/shop
```

## Usual mistakes

- **`dirname "$0"`** works too when the script is run. In a file that's read with `source`, `$0` is the name of
  the shell or of the other script, while `${BASH_SOURCE[0]}` is still this file.
- **Forgotten quotes.** A folder with a space in its name breaks the line. Keep all of them; quotes inside
  `"$( )"` are separate ones and don't clash.
- **`sh count.sh`**: `BASH_SOURCE` only exists in Bash.
