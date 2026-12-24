---
title: Shell scripts in containers and CI
description: "What is different about shell scripts in a Dockerfile, a container's start script and a CI pipeline: sh instead of Bash, signals, secrets, exit statuses."
category: Write better scripts
keywords: [docker entrypoint, dockerfile RUN, exec "$@", CMD shell form, github actions bash, gitlab ci script, pipeline script, bash not found in container, container ignores ctrl+c]
related: [guides/docker-basics, guides/bash-sh-zsh, guides/strict-mode, commands/exec, syntax/trap, guides/run-a-script-as-a-service]
exercises: [stop-at-the-first-error, failure-in-the-middle, works-here-not-there]
setup: |
  mkdir -p app scripts
  printf 'port=8080\nname=@NAME@\n' > app/shop.conf.template
  printf '#!/usr/bin/env bash\necho "building the shop"\n' > scripts/build.sh
  printf '#!/usr/bin/env bash\nif [[ -d app ]]; then\n  echo "uploading"\n' > scripts/upload.sh
---

A script that works on your machine often fails in a container or in a build pipeline. The reasons are nearly
always the same: another shell, an empty environment, nobody at the keyboard, or a signal that doesn't arrive.

## The shell is often not Bash

`RUN` lines in a Dockerfile are run by `/bin/sh`. On Debian and Ubuntu images that's dash, which knows no arrays, no
`[[ ]]` and no `source`. On Alpine it's BusyBox. It understands some of that, but no arrays either. And images based
on Alpine have no Bash, unless somebody added it:

```
/bin/sh: bash: not found
```

A script that begins with `#!/bin/bash` gives a more confusing message there. The missing file is Bash, not your
script:

```
exec /entrypoint.sh: no such file or directory
```

You have two ways out:

- Install it: `RUN apk add --no-cache bash`.
- Write the script for `sh`: first line `#!/bin/sh`, only `[ ]`, no arrays. With this first line, ShellCheck finds
  what's left of Bash in it. `sh -n script.sh` isn't enough: it doesn't complain about `[[ ]]`.

If Bash is installed and you still see "no such file or directory", the first line has Windows line endings. See
[bad interpreter](/errors/bad-interpreter/).

## Errors in a RUN line

Docker stops the build when a `RUN` line ends with an error. But only the last command decides:

```dockerfile
# Goes on when curl fails, with an empty file: the exit status is the one of sort
RUN curl -fsSL https://shop.example/prices.csv | sort > /srv/prices.csv

# Stops when curl fails
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
RUN curl -fsSL https://shop.example/prices.csv | sort > /srv/prices.csv
```

`SHELL` needs an image that has Bash. On Alpine, begin the line with `set -o pipefail;` instead: its `sh` knows that
too. For the same reason, join commands with `&&`, not with `;`:

```run
sh -c 'cd /does-not-exist; echo "the build goes on"'
sh -c 'cd /does-not-exist && echo "the build goes on"' || echo "the build stops"
```

```output
sh: cd: line 0: can't cd to /does-not-exist: No such file or directory
the build goes on
sh: cd: line 0: can't cd to /does-not-exist: No such file or directory
the build stops
```

## The start script: finish with exec

Many images start with a small script that prepares something and then starts the real program:

```run
cat > app/entrypoint.sh <<'END'
#!/bin/sh
set -eu
sed "s/@NAME@/${SHOP_NAME:?is not set}/" app/shop.conf.template > app/shop.conf
echo "settings written"
exec "$@"
END
chmod +x app/entrypoint.sh
SHOP_NAME=Harbour app/entrypoint.sh cat app/shop.conf
```

```output
settings written
port=8080
name=Harbour
```

```dockerfile
ENTRYPOINT ["/app/entrypoint.sh"]
CMD ["shop-server", "--port", "8080"]
```

`"$@"` is what `CMD` says, or what somebody writes after the image's name in `docker run`. The word `exec` is the
important part: the program **replaces** the shell instead of being started by it.

"permission denied" at the start means that the script has no `x` permission in the image. `COPY --chmod=755` sets it.

## Why it takes ten seconds to stop

`docker stop` sends the signal `TERM` to the first process in the container, and `KILL` ten seconds later if it's
still there. When a shell is the first process, it doesn't pass the signal on. The program behind it never hears of
it and is killed in the middle of its work.

So make sure that the program itself is the first process:

- in the start script: `exec "$@"`, as above;
- in the Dockerfile: the form with brackets, `CMD ["shop-server"]`. Without them, `CMD shop-server` runs
  `/bin/sh -c "shop-server"`, often with a shell left in front of the program.

The first process of a container is special: `TERM` and Ctrl+C only end it if it has code of its own to react to them.
Many programs don't. Then start the container with `docker run --init`, or `init: true` in a Compose file. That puts a
tiny program in front, which passes on the signals.

If the first process is your own script, it needs a `trap`. Bash runs it only when the current command has ended, so
start long commands with `&` and wait for them:

```sh
trap 'exit 0' TERM
while true; do
  ./fetch-orders
  sleep 60 &
  wait $!
done
```

## In a CI pipeline

GitHub Actions, GitLab CI and the others run your lines in a fresh machine or container.

- **Which shell?** GitHub Actions on Linux runs a `run:` step with `bash -e`: it stops at an error, but not at one
  inside a pipe. If you write `shell: bash` in the step, it also sets `pipefail`. GitLab CI takes Bash if the image
  has it, otherwise `sh`. Don't depend on it: put more than three lines into a script file with its own first line
  and `set -euo pipefail`. Then you can also run it at home.
- **Nobody answers.** There's no keyboard, so a command that asks a question gives up, or waits until the job is cut
  off. Use the option that says yes, such as `apt-get install -y`.
- **No terminal.** Programs then print no colours and no progress bars, which is what you want in a log. In your own
  scripts, `[ -t 1 ]` tells you whether the output goes to a terminal.
- **The exit status is the result.** Without `set -e`, a script that ends with `echo done` is always green. If all
  checks should run, even after one has failed, remember the failure and pass it on at the end:

```run
cat > check.sh <<'END'
#!/usr/bin/env bash
set -uo pipefail
failed=0
for script in scripts/*.sh; do
  if bash -n "$script"; then
    echo "ok      $script"
  else
    echo "FAILED  $script"
    failed=1
  fi
done
exit "$failed"
END
bash check.sh
echo "exit status: $?"
```

```output
ok      scripts/build.sh
scripts/upload.sh: line 4: syntax error: unexpected end of file…
FAILED  scripts/upload.sh
exit status: 1
```

## Secrets don't belong in the log

- **`set -x` prints every value**, also a password. Switch it off around such lines, or don't use it in CI.
- **Arguments are visible** to every process on the machine (`ps`). Give a password through a variable, a file or the
  standard input: `docker login --password-stdin`.
- **`ENV` and `ARG` in a Dockerfile stay in the image.** Everybody who has the image can read them with
  `docker history`. Use `RUN --mount=type=secret,id=token` instead. Only this one line can then read the secret, from
  `/run/secrets/token`. You pass it with `docker build --secret id=token,src=token.txt .`
- **CI systems hide only the secrets they know**, with `***` or `[MASKED]`. They don't recognise one that a script has
  changed, for example with `base64`. In GitLab, you have to mark a variable as masked first.

## Try it at home first

It takes long until a pipeline finds a typing mistake. Run the script in the same image on your own machine:

```sh
docker run --rm -it -v "$PWD":/work -w /work debian:stable-slim bash ./build.sh
```

Without Docker, `env -i` starts the script with an empty environment. That shows which of your own variables it needs:

```sh
env -i PATH=/usr/bin:/bin HOME=/tmp bash ./build.sh
```

And let the pipeline check the scripts themselves: `bash -n` for the syntax and ShellCheck for the usual mistakes. See
[test your scripts](/guides/test-your-scripts/).
