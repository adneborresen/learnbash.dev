---
title: How do I read a value from a YAML file?
description: "Use yq, not grep. Two different programs have this name: what works with both, how to change a value and keep the comments, and YAML to JSON."
category: Text and variables
keywords: [parse yaml, yaml bash, yq, yaml to json, read yaml, change yaml value, docker compose yaml, kubernetes yaml, xml to json]
related: [commands/jq, guides/read-csv-and-json, guides/docker-basics, howto/read-a-settings-file, howto/change-a-setting-in-a-file]
exercises: [orders-from-json, pick-from-the-json]
---

```sh
yq -r '.services.web.image' compose.yaml
```

`yq` is [`jq`](/commands/jq/) for YAML: the same kind of path leads to the value. It usually has to be installed first. (It isn't on the
practice machine, so the examples can't be run here. We ran them with both programs called `yq`, see below.)

The examples use this file:

```yaml
# The shop
services:
  web:
    image: nginx:1.29   # keep in step with the test server
    ports:
      - "127.0.0.1:8080:80"
      - "127.0.0.1:8443:443"
  db:
    image: postgres:17
```

```
$ yq -r '.services.web.image' compose.yaml
nginx:1.29
$ yq -r '.services.web.ports[]' compose.yaml
127.0.0.1:8080:80
127.0.0.1:8443:443
$ yq -r '.services[].image' compose.yaml
nginx:1.29
postgres:17
$ yq -r '.services.cache.image // "none"' compose.yaml
none
```

`[]` goes through a list. `//` gives the value for when there's nothing. Without it, you get the word `null`, and your script goes on with that.

## Which yq do you have?

Two programs have the same name:

| | From Mike Farah | For Python, a layer around `jq` |
|---|---|---|
| `yq --version` | names `mikefarah` | only a number |
| Get it with | `brew install yq`, `snap install yq`, `apk add yq-go`, or one file from its page on GitHub | `apt install yq` on Debian and Ubuntu |
| Without `-r` | `nginx:1.29` | `"nginx:1.29"` |
| Prints | YAML | JSON, or YAML with `-y` |
| Comments when you change a file | stay | are lost |

If your script should work with both, always write `-r`, and only read.

## Change a value

With Mike Farah's `yq`, `-i` writes the change into the file:

```sh
yq -i '.services.web.image = "nginx:1.30"' compose.yaml
```

The comment at the end of the line is still there. Blank lines and extra spaces may change, so look at the difference before you commit.
Take a value from a variable with `strenv`, not by gluing it into the quotes:

```sh
image=nginx:1.31 yq -i '.services.web.image = strenv(image)' compose.yaml
```

The Python one does it with `--arg`, like `jq`: `yq -y --arg image nginx:1.31 '.services.web.image = $image' compose.yaml`.

## YAML to JSON

```sh
yq -o=json '.' compose.yaml     # Mike Farah's
yq '.' compose.yaml             # the Python one
```

Then `jq` can do the rest. Without any `yq`, Python can help if its YAML module is there:

```sh
python3 -c 'import json, sys, yaml; print(json.dumps(yaml.safe_load(sys.stdin)))' < compose.yaml
```

## Why not grep?

`grep 'image:' compose.yaml` finds the images of all services, together with the comments. YAML can also write the same thing in several ways, for
example `web: {image: nginx:1.29}` on one line. For a quick look by eye, `grep` is fine. In a script, it breaks when somebody tidies up
the file.

## Usual mistakes

- **`Error: unknown shorthand flag: 'y' in -y`** or **`jq: Unknown option -o=json`**: the example was for the other `yq`.
- **Double quotes around the path.** The shell replaces `$` and removes `"` inside. Take single quotes.
- **A dash in a name.** `.my-service` is read as a subtraction by the Python one. Write `.["my-service"]`, which works with both.
- **`no`, `on` and `yes` without quotes.** Some programs read them as true or false. Put quotes around them in the file: `country: "no"`.
