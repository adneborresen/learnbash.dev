---
title: How do I keep passwords out of my script?
description: Keep passwords and API keys in a file only you can read, pass them on without showing them in the process list, and never put them in Git.
category: Inside a script
keywords: [store password securely, secrets, api key in script, credentials, environment variable password, .env file, chmod 600, password in git, hardcoded password, token]
related: [howto/ask-for-a-password, howto/read-a-settings-file, commands/chmod, syntax/environment-variables, guides/permissions]
exercises: [permissions-in-numbers]
setup: |
  host_names api.example
  mkdir -p /srv/www/cgi-bin
  cat > /srv/www/cgi-bin/orders <<'CGI'
  #!/bin/sh
  if [ "$HTTP_AUTHORIZATION" = "Bearer t-4711-lamp" ]; then
    printf 'Content-Type: text/plain\n\n12 new orders\n'
  else
    printf 'Status: 401 Unauthorized\nContent-Type: text/plain\n\nwho are you?\n'
  fi
  CGI
  chmod 755 /srv/www/cgi-bin/orders
  start_web_server /srv/www 80
  mkdir -p .config/shop
  echo t-4711-lamp > .config/shop/token
  chmod 600 .config/shop/token
  # Ada's nightly job is running, with the password as an argument
  printf '#!/bin/bash\nwhile :; do sleep 60; done\n' > /usr/local/bin/dump-shop
  chmod 755 /usr/local/bin/dump-shop
  useradd -M ada
  su -s /bin/bash -c '/usr/local/bin/dump-shop --password=lamp-1971 > /dev/null 2>&1 < /dev/null &' ada
---

```sh
token=$(< ~/.config/shop/token)
```

Put the password alone into a small file in your home folder, and let the script read it. `$(< file)` is the
contents of the file. The script can then be copied, shown to others and put into Git, and changing the password
doesn't mean changing the script.

## Create the file

Only you may read it: that's mode 600. Set it before the password is in the file, and write the password in an
editor. With `echo password > file` it would stay in your shell's history.

```sh
mkdir -p ~/.config/shop
install -m 600 /dev/null ~/.config/shop/token   # empty; replaces an old one
nano ~/.config/shop/token
```

A script can refuse to work with a file that others can read, as `ssh` does with keys:

```run
cat > orders.sh <<'END'
#!/bin/bash
set -euo pipefail
file=~/.config/shop/token
if [[ $(stat -L -c %a "$file") != [64]00 ]]; then
  echo "others can read $file. Run: chmod 600 $file" >&2
  exit 1
fi
token=$(< "$file")
curl -fsS -H @- http://api.example/cgi-bin/orders \
  <<< "Authorization: Bearer $token"
END
bash orders.sh
chmod 644 ~/.config/shop/token
bash orders.sh
chmod 600 ~/.config/shop/token
```

```output
12 new orders
others can read /home/learner/.config/shop/token. Run: chmod 600 /home/learner/.config/shop/token
```

## Pass it on without showing it

The arguments of a program are visible to everybody on the machine, as long as it runs. A colleague's script is
at work here, and gives its database password away:

```run
ps -eo user,args | grep '[-]-password'
```

```output
ada      /bin/bash /usr/local/bin/dump-shop --password=lamp-1971
```

So hand passwords over in another way. Most programs offer one:

| Program | Instead of an argument |
|---|---|
| `curl` | `-H @-` reads the header from the input, as above; `--netrc` uses `~/.netrc` |
| [`mysql`, `mysqldump`](/guides/databases-from-the-shell/) | `~/.my.cnf`, or `--defaults-extra-file=FILE` as the first option |
| `psql`, `pg_dump` | `~/.pgpass` |
| `docker login` | `--password-stdin` |
| `ssh`, `rsync` | a key instead of a password: see [SSH keys](/guides/ssh-keys/) |

All these files need mode 600 as well.

## What about environment variables?

`export DB_PASSWORD=…` is better than an argument: only you and root can see it. But every program that the
script starts gets it too, and some write their whole environment into a log when they crash. It's the usual way
in containers and CI systems, which keep the value in a store for secrets. Take it from there, and never write
it into the file that describes the container or the pipeline.

A script can accept both:

```sh
token=${SHOP_TOKEN:-$(< ~/.config/shop/token)}
```

## Never in Git

Git keeps every version. A password that was committed once can be found by everybody who has a copy, also after
you've deleted the line. If the file with the passwords is in the project's folder, often under the name `.env`,
put it into `.gitignore` before the first commit:

```sh
echo '.env' >> .gitignore
git check-ignore -v .env            # prints the rule that ignores the file
git log --all --oneline -- .env     # was it ever committed?
```

`.gitignore` does nothing for a file that Git already knows. `git rm --cached .env` takes it out of Git and leaves
it on your disk.

If it has been pushed, **change the password first**. Cleaning up the history comes second: you can't know who
has seen it.

## Usual mistakes

- **Base64 or a file name beginning with a dot** hides nothing. `base64 -d` turns the text back.
- **`set -x` and logs** show the values of variables. Switch tracing off around such lines.
- **The password on the command line in cron.** The crontab is a file too, and the running command is in `ps`.
  Let the script read the file.
- **One password for everything.** Give each script its own key, with only the rights it needs. Then you can
  withdraw it without breaking the rest.
