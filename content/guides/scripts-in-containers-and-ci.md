---
title: Shell scripts in containers and CI
description: "What is different about shell scripts in a Dockerfile, a container's start script and a CI pipeline: sh instead of Bash, signals, secrets, exit statuses."
category: Write better scripts
keywords: [docker entrypoint, dockerfile RUN, exec "$@", CMD shell form, github actions bash, gitlab ci script, pipeline script, bash not found in container, container ignores ctrl+c]
related: [guides/bash-sh-zsh, guides/strict-mode, commands/exec, syntax/trap, guides/run-a-script-as-a-service]
exercises: [stop-at-the-first-error, failure-in-the-middle, works-here-not-there]
setup: |
  mkdir -p app
  printf 'port=8080\nname=@NAME@\n' > app/shop.conf.template
---

A script that works on your machine often fails in a container or in a build pipeline. The reasons are nearly
always the same few: another shell, an empty environment, nobody at the keyboard, and a signal that doesn't
arrive.

## The shell is often not Bash

`RUN` lines in a Dockerfile are run by `/bin/sh`. On Debian and Ubuntu images that's dash, on Alpine it's BusyBox.
Neither knows `[[ ]]`, arrays or `source`. Images based on Alpine have no Bash at all:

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
- Write the script for `sh`: first line `#!/bin/sh`, only `[ ]`, no arrays. `dash -n script.sh` or ShellCheck finds
  what's left of Bash in it.

The same message with Bash installed means Windows line endings in the first line. See
[bad interpreter](/errors/bad-interpreter/).

## Errors in a RUN line

Docker stops the build when a `RUN` line ends with an error. But only the last command decides:

```dockerfile
# Goes on when curl fails: the exit status is the one of tar
RUN curl -fsSL https://shop.example/tool.tar.gz | tar -xz -C /opt

# Stops when curl fails
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
RUN curl -fsSL https://shop.example/tool.tar.gz | tar -xz -C /opt
```

`SHELL` needs an image that has Bash. Join commands with `&&`, not with `;`, for the same reason:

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

## Why it takes ten seconds to stop

`docker stop` sends the signal `TERM` to the first process in the container, and `KILL` ten seconds later if it's
still there. When a shell is the first process, the signal ends there. The program behind it never hears of it and
is killed in the middle of its work.

So make sure that the program itself is the first process:

- in the start script: `exec "$@"`, as above;
- in the Dockerfile: the form with brackets, `CMD ["shop-server"]`. Without them, `CMD shop-server` runs
  `/bin/sh -c "shop-server"`, with a shell in front of it.

If the first process is your own script, it has to react to the signal: `trap 'exit 0' TERM`. The first process of a
container is special. Without a `trap`, `TERM` doesn't end it at all.

This also explains why some containers ignore Ctrl+C. `docker run --init` puts a tiny program in front that passes
on the signals.

## In a CI pipeline

GitHub Actions, GitLab CI and the others run your lines in a fresh machine or container.

- **Which shell?** GitHub Actions on Linux runs a `run:` step with `bash -e`. Only with `shell: bash` it also sets
  `pipefail`. GitLab CI takes Bash if the image has it, otherwise `sh`. Don't depend on it: put more than three lines
  into a script file with its own first line and `set -euo pipefail`. Then you can also run it at home.
- **Nobody answers.** A command that asks a question waits until the job is cut off. Use the option that says yes
  (`apt-get install -y`), or close the input: `command < /dev/null`.
- **No terminal.** Programs then print no colours and no progress bars, which is what you want in a log. Test it
  with `[ -t 1 ]` in your own scripts.
- **The exit status is the result.** A script that ends with `echo done` is always green. Pass the failure on:

```run
cat > check.sh <<'END'
#!/usr/bin/env bash
set -uo pipefail
failed=0
for test in "test 2 -gt 1" "test 1 -gt 2"; do
  if $test; then
    echo "ok      $test"
  else
    echo "FAILED  $test"
    failed=1
  fi
done
exit "$failed"
END
bash check.sh
echo "exit status: $?"
```

```output
ok      test 2 -gt 1
FAILED  test 1 -gt 2
exit status: 1
```

## Secrets don't belong in the log

- **`set -x` prints every value**, also a password. Switch it off around such lines, or don't use it in CI.
- **Arguments are visible** to every process on the machine (`ps`). Give a password through a variable, a file or the
  standard input: `docker login --password-stdin`.
- **`ENV` and `ARG` in a Dockerfile stay in the image.** Everybody who has the image can read them with
  `docker history`. Use `RUN --mount=type=secret,id=NAME`.
- CI systems hide the secrets they know with `***`. They don't recognise them once a script has changed them, for
  example with `base64`.

## Try it at home first

Waiting for a pipeline to find a typing mistake is slow. Run the script in the same image on your own machine:

```sh
docker run --rm -it -v "$PWD":/work -w /work debian:stable-slim bash ./build.sh
```

Without Docker, `env -i` at least shows what your script silently takes from your own environment:

```sh
env -i PATH=/usr/bin:/bin HOME=/tmp bash ./build.sh
```

And let the pipeline check the scripts themselves: `bash -n` for the syntax and ShellCheck for the usual mistakes. See
[test your scripts](/guides/test-your-scripts/).
