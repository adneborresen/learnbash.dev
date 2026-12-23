---
title: How do I check whether a command is installed?
description: Test with command -v whether a program exists before a script needs it, for one or for several programs, and say what's missing.
category: Inside a script
keywords: [check if program exists, command exists, command -v, which in script, check dependencies, is jq installed, required programs, check if a program exists, check command exists]
related: [commands/command, commands/type, errors/command-not-found, howto/compare-versions, guides/where-commands-come-from]
exercises: [which-one-runs, only-if]
---

```sh
if ! command -v jq > /dev/null; then
  echo "This script needs jq. Please install it first." >&2
  exit 1
fi
```

`command -v` prints where a command is, and succeeds if there is one. Here only the success counts, so the path
goes to `/dev/null`. Put the check at the top: then the script stops before it has done half of its work.

## Several commands

Collect what's missing, so that people don't have to find out one by one:

```run
cat > report.sh <<'END'
#!/bin/bash
set -euo pipefail
missing=()
for name in curl jq git pandoc; do
  command -v "$name" > /dev/null || missing+=("$name")
done
if (( ${#missing[@]} > 0 )); then
  echo "Please install: ${missing[*]}" >&2
  exit 1
fi
echo "Here the work begins."
END
bash report.sh
```

```output
Please install: git pandoc
```

## Use what's there

If two programs can do the job, take the first one that exists:

```run
cat > fetch.sh <<'END'
#!/bin/bash
if command -v aria2c > /dev/null; then
  echo "downloading with aria2c"
elif command -v curl > /dev/null; then
  echo "downloading with curl"
else
  echo "Neither aria2c nor curl is installed." >&2
  exit 1
fi
END
bash fetch.sh
```

```output
downloading with curl
```

## In the terminal

`type` answers the same question for you, with more detail:

```run
type curl
type git
```

```output
curl is /usr/bin/curl
-bash: type: git: not found
```

If it's missing, the package often has the name of the command, but not always: `dig` is in `bind9-dnsutils` on
Debian and Ubuntu. Ubuntu usually names the package when you type a command it doesn't have. Elsewhere, a web search
for "dig command package" finds it.

## Usual mistakes

- **`which`** is a program of its own. Some systems don't have it, and some versions don't report a failure.
  `command -v` is built into Bash and `sh`.
- **`if [ command -v jq ]`** gives `[: -v: binary operator expected`, and the answer is always no. `command` is the
  command that `if` runs: no brackets.
- **It's installed, but cron doesn't find it.** cron has a shorter `PATH`. Set `PATH` at the top of the script,
  before the check.
- **It's there, but too old.** Then the check says yes. [Compare the version](/howto/compare-versions/) too, if
  it matters.
- **Installing it without asking.** A script that runs `sudo apt install` by itself surprises people. Say what's
  missing and leave the decision to them.
