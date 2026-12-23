# The reference and the guides

Every page there is or should be, so that authors can link to pages somebody else is writing.
How to write one: [authoring.md](authoring.md#documents). The models are `content/commands/grep.md`,
`content/syntax/pipe.md` and `content/errors/command-not-found.md`.

## What makes a page good

- **It answers the question somebody searched for in its first screen.** The most common use comes
  first, with a real example and its real output. Then what people need next. Options nobody uses
  aren't mentioned.
- **It's true.** Every `run` block is run by the tests. Statements without an example are tried in the
  VM or checked against its manual pages. Say when other systems (macOS, BusyBox, older Bash) behave
  differently, if people run into it.
- **It warns before damage.** Commands that delete or overwrite show how to look first.
- **It ends with the usual mistakes**: what people type, what they see, what to do instead.
- **It's short.** 40 to 150 lines. A page isn't a manual: the manual page is one `man` away.
- **Examples use small, believable files** (a shop's orders, a web server's log), created by
  `setup`, never `foo` and `bar`. Different pages use different files.

## Commands: `content/commands/`

| Category | Pages |
|---|---|
| Files and folders | ls cd pwd mkdir rmdir cp mv rm touch ln tree stat mktemp basename dirname realpath rename |
| Reading files | cat less head tail wc nl tac nano vi strings xxd |
| Searching | grep find which |
| Working with text | sort uniq cut tr sed awk tee paste join comm diff cmp column fold rev shuf split xargs printf iconv |
| Shell built-ins | echo read export alias source type history test set shift exit unset declare eval exec wait trap getopts mapfile jobs help command pushd umask time let |
| Processes | ps top kill pkill pgrep nohup nice timeout watch lsof sleep flock crontab |
| Permissions and users | chmod chown chgrp sudo su id whoami groups useradd usermod userdel groupadd passwd |
| Archives and copies | tar gzip zip rsync dd sha256sum base64 patch |
| Disk and system | df du mount free uptime uname date cal env hostname who dmesg systemctl journalctl apt man lsblk |
| Network | curl wget ssh scp sftp ssh-keygen ping nc ss ip dig |
| Data and calculation | jq bc seq expr factor numfmt |

`zip`, `systemctl`, `journalctl`, `apt`, `lsblk` and `dig` aren't on this machine: their examples are `sh`
blocks with the output in a plain block, and the page says so in one sentence. `pushd` also covers `popd` and `dirs`,
`jobs` covers `fg` and `bg`, `declare` covers `local` and `readonly`, `gzip` covers `gunzip` and `zcat`.
A page's options are listed the way this machine's version has them.

## Bash syntax: `content/syntax/`

| Category | Pages |
|---|---|
| Basics | comments shebang quoting escape semicolon exit-status and-or background subshell command-group line-continuation |
| Variables and expansion | variables environment-variables command-substitution arithmetic parameter-expansion default-values string-operations brace-expansion glob word-splitting special-variables positional-parameters arrays associative-arrays ansi-c-quoting random |
| Tests and decisions | if test file-tests compare-strings compare-numbers regex-match case |
| Loops and functions | for-loop while-loop read-lines break-continue functions local-variables select |
| Input and output | pipe redirect-output redirect-input redirect-errors dev-null here-document here-string process-substitution |
| Script options | strict-mode debugging trap getopts shopt |

`getopts` and `trap` have a command page (the options, short) and a syntax page (how to use it in a script).

## Error messages: `content/errors/`

The title is the message as people see it, without the changing parts.

| Category | Pages |
|---|---|
| Running commands | command-not-found argument-list-too-long invalid-option missing-operand broken-pipe killed event-not-found connection-refused host-key-verification-failed permission-denied-publickey could-not-resolve-host |
| Files and permissions | permission-denied no-such-file-or-directory is-a-directory not-a-directory file-exists directory-not-empty no-space-left-on-device operation-not-permitted read-only-file-system device-or-resource-busy not-in-the-sudoers-file |
| Syntax errors | unexpected-token unexpected-end-of-file unexpected-eof-matching conditional-binary-operator missing-bracket arithmetic-syntax-error bad-substitution |
| Scripts | bad-interpreter cannot-execute-binary-file unary-operator-expected too-many-arguments integer-expression-expected ambiguous-redirect unbound-variable not-a-valid-identifier readonly-variable division-by-0 value-too-great-for-base null-byte |

## Guides: `content/guides/`

| Category | Pages |
|---|---|
| Start here | open-a-terminal first-ten-commands get-help keyboard-shortcuts cheat-sheet linux-folders terminal-shell-bash |
| Understand the shell | how-bash-reads-a-line quoting filenames-with-spaces wildcards-and-regular-expressions output-errors-and-pipes where-commands-come-from startup-files bash-sh-zsh |
| Write better scripts | script-template strict-mode debug-a-script pitfalls safe-loops-over-files command-line-options read-csv-and-json dates-and-times parallel test-your-scripts one-liners |
| Work on servers | permissions ssh-keys cron read-logs processes-and-signals disk-full server-is-slow website-is-down backups first-hour-on-a-server interview-questions |
