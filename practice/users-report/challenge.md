---
id: users-report
title: Who can log in?
kind: script
level: Medium
topics: [text, loops, permissions]
check: state
edit: [users.sh]
---

## Task

Once a year, somebody has to go through the accounts of every server and ask: who are these people?
Write `~/users.sh`, so that `./users.sh FILE` lists the people in a file like `/etc/passwd`. Each
line of such a file is one account, with seven fields between colons:

```
name:password:id:group:comment:home:shell
```

An account belongs to a person who can log in if both of these are true:

- Its **id is 1000 or more**. The lower ones belong to the system.
- Its **shell lets people in**. Every shell does, except programs called `nologin` or `false`, in
  whatever folder they are. If the last field is empty, the account has the standard shell, which
  lets people in too.

For each of them, the script prints the name, the id and the home folder, with the lowest id first:

```
ingrid 1004 /home/ingrid
pavel 1017 /home/pavel
```

- Without FILE, the script looks at `/etc/passwd`.
- If the file can't be read, there is a message on the error output, nothing on the normal output,
  and exit status 1.

`~/office.passwd` comes from the office server and is there to try it on. How much space there is
between the three doesn't matter.

## Hint 1

Take each line apart into its fields and decide with two of them. Look closely at the accounts in
`office.passwd`: the words `nologin` and `false` can also be part of something else.

## Hint 2

`while IFS=: read -r name _ id _ _ home shell` gives you the fields of a line by name, and `_` is
for the ones you don't need. `case $shell in */nologin | */false) continue ;; esac` skips a line.
`done < "$file" | sort -k 2,2n` puts the output in order, by the number in the second place.
`${1:-/etc/passwd}` is the first argument, or this file.

## Explanation

```sh
while IFS=: read -r name _ id _ _ home shell; do
  ((id >= 1000)) || continue
  case $shell in
    */nologin | */false) continue ;;
  esac
  echo "$name $id $home"
done < "$file" | sort -k 2,2n
```

`IFS=:` in front of `read` splits the line at colons, for this one command only. Two colons in a row
are an empty field, so nothing moves to the wrong place if the comment is missing.

The question is about one field, so ask that field. `grep -v nologin` looks at the whole line. It
would throw out everybody with that word in the name or the comment, and `grep bash` would lose
everybody with another shell. In a report like this, one missing person is worse than one too many.

`sort -k 2,2n` compares the ids as numbers. As text, 10001 comes before 1002.

`read` has one weakness: if the last line of the file doesn't end with a newline, `read` fills the
variables but reports failure, and the loop ends without handling it. `|| [ -n "$name" ]` after
`read` catches that.

`awk` was made for files with fields, and here it needs only one line:

```sh
awk -F : '$3 >= 1000 && $7 !~ /\/(nologin|false)$/ { print $1, $3, $6 }' "$file" | sort -k 2,2n
```

That a person's id begins at 1000 is a convention of most Linux systems, not a law. And a
locked password only stops people who log in with a password: with an SSH key they may still get in.
In a large company, the accounts often don't come from this file at all. `getent passwd` prints
those as well.
