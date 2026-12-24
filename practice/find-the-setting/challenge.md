---
id: find-the-setting
title: Where is it set?
kind: drill
level: Easy
topics: [search]
check: answer
answer_label: File
expected_answer: etc/shop/conf.d/20-login.conf
---

## Task

The shop logs customers out after 900 seconds. That is too soon, but nobody remembers where it is
set. You only know the name of the setting, `session_timeout`, and that it is somewhere in the
server's configuration. A copy of it is in `~/etc`.

Which file sets `session_timeout` to 900? Enter its path, starting with `etc/`, for example
`etc/hosts.conf`.

- The programs only read files whose names end in `.conf`.
- A line that starts with `#` is a comment and sets nothing.

## Hint 1

Don't open the files one by one. Search all of them for the name of the setting, and read the few
lines that come back.

## Hint 2

`grep` searches a folder and everything in it with `-r`. It prints the name of the file in front of
each line. Which of the lines is not a comment, not a longer name, and not in a file that is never
read?

## Explanation

```sh
grep -rn session_timeout ~/etc
```

`-r` searches every file below the folder and puts its name in front of each match. `-n` adds the
line number, so that you can open the file in the right place.

The search finds more than one line, and for a question you ask once, reading them is quicker than
thinking of a perfect pattern:

| What was found | Why it isn't the one |
|---|---|
| `#session_timeout = 900` | a comment, left over from an earlier version |
| `basket_session_timeout`, `session_timeout_warning` | other settings, whose names contain this one |
| `20-login.conf.bak` | a copy whose name doesn't end in `.conf`, so it isn't read |
| `README` | only describes the setting |

The value is written without spaces, `session_timeout=900`. A search for `session_timeout = 900`
finds comments and the setting of the basket, but not the line you need. Search for the name alone
and add as little as possible.

If there are too many matches, describe the line more precisely and look only at the files that
count:

```sh
grep -rnE '^\s*session_timeout\s*=' --include='*.conf' ~/etc
```

`^\s*` allows only spaces before the name, which rules out comments and longer names in front.
`\s*=` rules out names that go on.
