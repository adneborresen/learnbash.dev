---
title: "Strict mode: `set -euo pipefail`"
description: Make a script stop at the first error, at misspelt variables and at failures inside a pipeline.
category: Script options
keywords: ["set -e", "set -u", pipefail, errexit, nounset, stop script on error, exit on error, fail fast, "Illegal option -o pipefail"]
related: [commands/set, guides/strict-mode, syntax/trap, syntax/exit-status, errors/unbound-variable]
exercises: [stop-at-the-first-error, a-name-that-isnt-set, failure-in-the-middle, it-carried-on]
setup: |
  printf 'lamp 25\ndesk 140\n' > prices.txt
---

## The first lines of a script

```sh
#!/bin/bash
set -euo pipefail
```

Without the second line, a script goes on after an error, with whatever is there or missing by then. With it, the
script stops:

```run
cat > publish.sh << 'EOF'
#!/bin/bash
set -euo pipefail
cp price-list.txt website.txt
echo "published"
EOF
bash publish.sh; echo "exit status: $?"
```

```output
cp: cannot stat 'price-list.txt': No such file or directory
exit status: 1
```

`published` is never printed, and the exit status tells the caller that something failed.

| Part | Stops the script when |
|---|---|
| `-e` | a command fails |
| `-u` | a variable is used that was never set |
| `-o pipefail` | *any* command of a pipeline fails, not only the last one (needs `-e` as well) |

## `-u`: misspelt names

```run
cat > clean.sh << 'EOF'
set -u
folder=old-photos
echo "deleting /srv/$foler"
EOF
bash clean.sh
```

```output
clean.sh: line 3: foler: unbound variable
```

The message names the variable that was never set. Without `-u`, the script would have gone on with `/srv/` alone.
When a variable may be missing, say so by giving a default: `${1:-}` is empty if there's no first argument,
`${PORT:-8080}` is 8080 if `PORT` isn't set. More under [unbound variable](/errors/unbound-variable/).

## `pipefail`: failures in the middle

Normally only the last command of a pipeline counts:

```run
cat missing.txt 2> /dev/null | sort; echo "status: $?"
set -o pipefail
cat missing.txt 2> /dev/null | sort; echo "status: $?"
set +o pipefail
```

```output
status: 0
status: 1
```

## Commands that are allowed to fail

`grep` fails when it finds nothing, which is often fine. Tell the script:

```run
cat > count.sh << 'EOF'
set -euo pipefail
sofas=$(grep -c sofa prices.txt || true)
echo "sofas: $sofas"

if ! grep -q chair prices.txt; then
  echo "no chairs"
fi
EOF
bash count.sh
```

```output
sofas: 0
no chairs
```

- `command || true` accepts every failure.
- `if command; then` and `command || echo "…"` deal with it. A condition never stops the script.
- `status=0; command || status=$?` keeps the status, to look at it afterwards.

## Where `-e` doesn't stop

- For a command after `if`, `while`, `until` or `!`, or before `&&` and `||`. This also counts for everything
  inside a function that's called there: `if backup; then` switches `-e` off for the whole of `backup`.
- For `local name=$(command)`, `export name=$(command)` and `echo "$(command)"`. Only a plain
  `name=$(command)` stops.
- Inside `$( )`, a failure in the middle is ignored. `shopt -s inherit_errexit` changes that.
- For the command in `<(command)`.

So check the really important steps yourself: `cd "${folder:?}" || exit 1` is clear with and without `-e`.

## Where it stops unexpectedly

Some commands fail without a message, `grep` for example. The script then ends in silence. An
[`ERR` trap](/syntax/trap/) or `bash -x` shows which line it was.

`(( count++ ))` fails when `count` was 0, because the result of the calculation is 0, and that means "no":

```run
bash -ec 'count=0; (( count++ )); echo "never printed"'; echo "status: $?"
bash -ec 'count=0; count=$(( count + 1 )); echo "count: $count"'
```

```output
status: 1
count: 1
```

`[[ -f notes.txt ]] && cp notes.txt backup` as the *last* line of a function has the same effect when the file
isn't there: the function returns 1, and the script stops. Use `if` there.

With `pipefail`, `long-command | head -n 1` can fail with status 141, because `head` stops reading early.

## Usual mistakes

- **Typed at the prompt**, `set -e` closes your terminal after the next mistake. It belongs in scripts.
- **Written as `#!/bin/bash -e`**, it's lost when somebody starts the script with `bash script.sh`.
- **`set: Illegal option -o pipefail`**: the script was started with an older `sh`. Use `bash`.
- **Trusting it alone.** It's a safety net with holes. Add a clear message where something is likely to go wrong,
  and clean up with a [`trap`](/syntax/trap/).
