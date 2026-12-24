---
title: How do I fill in a template?
description: "Put values into a settings file or a letter from a script: envsubst, a here-document, sed or Bash alone, and what happens with & and / in a value."
category: Inside a script
keywords: [envsubst, template file, replace placeholders in a file, variables in a text file, create config file from variables, mail merge, envsubst only some variables, nginx template, gettext-base, fill in a letter]
related: [syntax/here-document, howto/variable-in-sed-or-awk, howto/change-a-setting-in-a-file, syntax/string-operations, syntax/environment-variables, guides/read-csv-and-json, howto/send-json-with-curl]
exercises: [invoice-run, several-lines-at-once, replace-in-place]
setup: |
  echo 'Dear @NAME@, your @ITEM@ is on its way.' > letter.txt
  printf '%s\n' order,name,item '417,Ada,desk lamp' '418,Noor,rug & mat' > orders.csv
---

```sh
export DOMAIN=shop.example.com PORT=8080
envsubst '$DOMAIN $PORT' < site.conf.template > site.conf
```

`envsubst` copies a text and puts your values in the place of `$DOMAIN` and `$PORT`. It's one of three good ways. Which one
fits depends on where the text is:

| The text | Take |
|---|---|
| is short, and only your script needs it | a [here-document](#the-text-is-in-the-script) |
| is a file with names such as `$PORT` in it | [`envsubst`](#a-file-with-names-envsubst) |
| is a file, and you don't want to install anything | markers such as `@NAME@`, and [Bash](#a-file-with-markers-bash-alone) |

## The text is in the script

Without quotes around `END`, Bash fills in the variables. A backslash keeps a `$` that belongs to the text:

```run
domain=shop.example.com port=8080
cat > site.conf <<END
server_name $domain;
proxy_pass http://127.0.0.1:$port;
proxy_set_header Host \$host;
END
cat site.conf
```

```output
server_name shop.example.com;
proxy_pass http://127.0.0.1:8080;
proxy_set_header Host $host;
```

## A file with names: envsubst

The program is in the package `gettext-base` on Debian and Ubuntu, and `gettext` in Homebrew. It isn't on this practice
machine, so we ran it on Ubuntu 24.04 and 26.04, with a template for nginx:

```
$ export DOMAIN=shop.example.com PORT=8080
$ grep '\$' site.conf.template
  server_name $DOMAIN;
    proxy_pass http://127.0.0.1:$PORT;
    proxy_set_header Host $host;
$ envsubst < site.conf.template | grep Host
    proxy_set_header Host ;
$ envsubst '$DOMAIN $PORT' < site.conf.template | grep Host
    proxy_set_header Host $host;
```

**Always say which names it may replace.** `$host` belongs to nginx. Without the list, `envsubst` takes it for one of your variables,
finds none, and leaves a gap without a warning. nginx then refuses the file:
`invalid number of arguments in "proxy_set_header" directive`.

A name in the list that has no value becomes empty too. This line above `envsubst` [stops the script](/syntax/default-values/) then:

```sh
: "${DOMAIN:?is missing}" "${PORT:?is missing}"
```

## A file with markers: Bash alone

Choose markers that never appear in the text, such as `@NAME@`. Then replace them with
[`${text//old/new}`](/syntax/string-operations/). This writes a letter for each line of a list. `tail -n +2` leaves out the titles,
and `read` cuts each line at the commas:

```run
cat letter.txt orders.csv
mkdir letters
template=$(< letter.txt)
tail -n +2 orders.csv | while IFS=, read -r order name item; do
  letter=${template//@NAME@/"$name"}
  letter=${letter//@ITEM@/"$item"}
  printf '%s\n' "$letter" > "letters/$order.txt"
done
cat letters/418.txt
```

```output
Dear @NAME@, your @ITEM@ is on its way.
order,name,item
417,Ada,desk lamp
418,Noor,rug & mat
Dear Noor, your rug & mat is on its way.
```

**The quotes around the new text are needed.** Since Bash 5.2, `&` means "what was found" there, unless it's in quotes:

```run
item='rug & mat'
echo "${template//@ITEM@/$item}"
```

```output
Dear @NAME@, your rug @ITEM@ mat is on its way.
```

The script also works with the old Bash of a Mac. But if everything is in quotes as well, as in `echo "${…/"$item"}"`, that Bash prints
the inner quotes too.

A list from a spreadsheet may have fields such as `"rug, blue"`, invisible characters at the ends of lines, and a last line that gets
lost. See [how to read CSV](/guides/read-csv-and-json/).

## With sed

`sed` is fine for values that you know, such as a number. Others can break it: `/` ends the new text, and `&` is again "what was found".

```run
item='pens 1/2 price'
sed "s/@ITEM@/$item/" letter.txt
```

```output
sed: -e expression #1, char 20: unknown option to `s'
```

If it has to be `sed`, [put a backslash in front of them](/howto/variable-in-sed-or-awk/#the-value-contains-or-a-backslash).

## Usual mistakes

- **`eval` on a template.** Some pages on the internet recommend it. But `eval` runs everything in the file that looks like a command.
  Whoever may write the template can then do with your account what they like.
- **A marker that nobody filled in**, because it's mistyped. Look before you use the result: `grep -rn '@[A-Z]*@' letters` should
  print nothing. For a settings file, also ask the program: `sudo nginx -t`, `sudo sshd -t`.
- **`envsubst` leaves a gap where the value should be.** The variable is set, but not [exported](/syntax/environment-variables/).
  Only those reach other programs.
- **`envsubst "$DOMAIN $PORT"`** replaces nothing. In double quotes, Bash has already put the values into the list. Use single quotes.
- **`${PORT:-80}` stays as it is.** `envsubst` only knows `$PORT` and `${PORT}`. Set the default in the script:
  `export PORT="${PORT:-80}"`.
- **`envsubst < site.conf > site.conf`** leaves an empty file. `>` empties it before anything is read. Write to another name.
- **A password in the result.** Other users may be able to read a new file. Put `umask 077` above, and only you can. A file that
  exists already keeps its rights: use [`chmod 600`](/commands/chmod/) on it first.
- **JSON.** A quote in a value breaks the file. Let [`jq`](/howto/send-json-with-curl/) write it.
