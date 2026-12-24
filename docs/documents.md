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
  differently, if people run into it. What needs systemd, disks, a firewall or a restart can't run in the VM: write it as
  an ordinary `sh` block, and try it on the emulated Ubuntu server, `scripts/server-lab.sh` (it needs Docker). Its output goes on
  the page, not one from memory.
- **It warns before damage.** Commands that delete or overwrite show how to look first.
- **It ends with the usual mistakes**: what people type, what they see, what to do instead.
- **It's short.** 40 to 150 lines. A page isn't a manual: the manual page is one `man` away.
- **Examples use small, believable files** (a shop's orders, a web server's log), created by
  `setup`, never `foo` and `bar`. Different pages use different files.

## Commands: `content/commands/`

| Category | Pages |
|---|---|
| Files and folders | ls cd pwd mkdir rmdir cp mv rm touch ln tree stat mktemp basename dirname realpath rename truncate shred mkfifo install |
| Reading files | cat less head tail wc nl tac nano vi strings xxd file |
| Searching | grep find which locate |
| Working with text | sort uniq cut tr sed awk tee paste join comm diff cmp column fold rev shuf split xargs printf iconv dos2unix pv |
| Shell built-ins | echo ulimit read export alias source type history test set shift exit unset declare eval exec wait trap getopts mapfile jobs help command pushd umask time let printenv true disown complete bind |
| Processes | ps top kill pkill pgrep nohup nice timeout watch lsof sleep flock crontab tmux killall pstree stty tput clear strace at script |
| Permissions and users | chmod chown chgrp sudo su id whoami groups useradd usermod userdel groupadd passwd last w chage visudo chattr getent setfacl |
| Archives and copies | tar gzip xz zip rsync dd sha256sum base64 patch bzip2 zstd md5sum openssl gpg |
| Disk and system | df du mount free uptime uname date cal env hostname who dmesg systemctl journalctl apt man lsblk apk dnf fdisk mkfs fsck chroot vmstat modprobe iostat nproc logger git make shutdown dpkg ldd logrotate sysctl |
| Network | curl wget ssh scp sftp ssh-keygen ping nc ss ip dig traceroute ssh-copy-id ssh-agent ifconfig netstat ufw firewall-cmd nmcli nslookup nmap tcpdump iptables |
| Data and calculation | jq bc seq expr factor numfmt |

`zip`, `file`, `systemctl`, `journalctl`, `apt`, `lsblk`, `dig`, `apk`, `dnf`, `fdisk`, `mkfs`, `strace`, `at`, `zstd`,
`openssl`, `gpg`, `git`, `make`, `ufw`, `firewall-cmd`, `nmcli`, `shutdown`, `locate`, `dpkg`, `nmap`, `tcpdump`, `logrotate`, `iptables`, `setfacl`, `fsck`, `iostat`
and `pv` aren't on this machine: their examples are `sh` blocks with the output in a plain block, and the page says so in
one sentence. `pushd` also covers `popd` and `dirs`,
`jobs` covers `fg` and `bg`, `declare` covers `local` and `readonly`, `gzip` covers `gunzip` and `zcat`, `true` covers
`false` and `:`, `killall` covers `pidof`, `truncate` covers `fallocate`, `nproc` covers `lscpu`, `complete` covers `compgen`,
`setfacl` covers `getfacl`, `iptables` covers `nft`.
A page's options are listed the way this machine's version has them.

## Bash syntax: `content/syntax/`

| Category | Pages |
|---|---|
| Basics | comments shebang quoting escape semicolon exit-status and-or background subshell command-group line-continuation |
| Variables and expansion | variables environment-variables command-substitution arithmetic parameter-expansion default-values string-operations brace-expansion glob word-splitting special-variables positional-parameters arrays associative-arrays ansi-c-quoting random |
| Tests and decisions | if test file-tests compare-strings compare-numbers regex-match case |
| Loops and functions | for-loop while-loop read-lines break-continue functions local-variables select |
| Input and output | pipe redirect-output redirect-input redirect-errors dev-null here-document here-string process-substitution coproc |
| Script options | strict-mode debugging trap getopts shopt |

`getopts` and `trap` have a command page (the options, short) and a syntax page (how to use it in a script).

## Error messages: `content/errors/`

The title is the message as people see it, without the changing parts.

| Category | Pages |
|---|---|
| Running commands | invalid-regular-expression command-not-found argument-list-too-long invalid-option missing-operand broken-pipe killed event-not-found connection-refused host-key-verification-failed permission-denied-publickey could-not-resolve-host address-already-in-use connection-timed-out unprotected-private-key ssl-certificate-problem segmentation-fault too-many-open-files cannot-fork unable-to-locate-package could-not-get-lock sed-unknown-option no-route-to-host unable-to-resolve-host too-many-authentication-failures term-not-set cannot-change-locale paths-must-precede-expression cannot-iterate-over-null connection-closed-by-remote-host failed-to-fetch unmet-dependencies sed-invalid-command-code no-matches-found not-booted-with-systemd service-failed loading-shared-libraries glibc-not-found a-terminal-is-required externally-managed-environment failed-to-push-some-refs no-matching-host-key-type |
| Files and permissions | permission-denied no-such-file-or-directory is-a-directory not-a-directory file-exists directory-not-empty no-space-left-on-device operation-not-permitted read-only-file-system device-or-resource-busy not-in-the-sudoers-file text-file-busy too-many-levels-of-symbolic-links file-name-too-long not-in-gzip-format wrong-fs-type docker-permission-denied |
| Syntax errors | unexpected-token unexpected-end-of-file unexpected-eof-matching conditional-binary-operator missing-bracket arithmetic-syntax-error bad-substitution |
| Scripts | bad-array-subscript bad-interpreter cannot-execute-binary-file unary-operator-expected too-many-arguments integer-expression-expected ambiguous-redirect unbound-variable not-a-valid-identifier readonly-variable division-by-0 value-too-great-for-base null-byte cannot-overwrite-existing-file bad-file-descriptor unexpected-operator |

## Guides: `content/guides/`

| Category | Pages |
|---|---|
| Start here | open-a-terminal first-ten-commands your-first-script symbols get-help commands-from-an-ai keyboard-shortcuts cheat-sheet linux-folders terminal-shell-bash glossary learning-plan from-windows for-teachers what-is-linux install-linux linux-certifications project-ideas classic-exercises fun-in-the-terminal modern-tools |
| Understand the shell | how-bash-reads-a-line quoting filenames-with-spaces characters-and-bytes wildcards-and-regular-expressions output-errors-and-pipes where-commands-come-from startup-files bash-sh-zsh which-text-tool awk-step-by-step sed-step-by-step regular-expressions find-step-by-step jq-step-by-step linux-and-macos dotfiles ubuntu-26-04 |
| Write better scripts | script-template style-guide strict-mode debug-a-script pitfalls safe-loops-over-files command-line-options read-csv-and-json use-a-web-api dates-and-times parallel test-your-scripts one-liners bash-or-python scripts-in-containers-and-ci git-basics bigger-scripts secure-scripts faster-scripts tab-completion bash-versions |
| Work on servers | permissions ssh-keys cron read-logs processes-and-signals disk-full server-is-slow website-is-down backups first-hour-on-a-server monitor-a-server run-a-script-as-a-service interview-questions package-managers networking-basics add-a-disk fstab lvm raid encrypt-a-disk selinux systemd-timers host-a-website vim-basics how-linux-starts docker-basics build-from-source databases-from-the-shell share-folders wireguard |

## How do I …?: `content/howto/`

Short answers to one question each. The models are `folder-of-the-script.md` and `ask-yes-or-no.md`.

- The title is the question as people ask it: "How do I get the folder of my script?"
- **The answer comes first**: a `sh` block with the command or the few lines to copy, before any heading.
  Then two or three sentences on how it works, and a `run` example with real output (or, if the answer can
  be run as it is, only that).
- Then the variations people need next, each with a heading that names the situation, and the usual
  mistakes. 60 to 130 lines, code included. For everything beyond that, link to the page or the guide about the subject.
- Choose the one way you'd recommend. Name a second one only if it's better in a situation you can state.
- What a page elsewhere already answers in its first screen gets no page here.

| Category | Pages |
|---|---|
| Text and variables | check-if-a-variable-is-set string-contains trim-spaces split-text-at-a-comma join-a-list name-without-extension last-part-of-a-path several-lines-in-a-variable remove-the-first-or-last-characters pad-with-zeros repeat-a-character is-it-a-number is-it-in-the-list loop-over-a-list sort-a-list first-and-last-of-a-list give-a-list-to-a-function get-a-result-from-a-function text-between-two-marks numbers-out-of-a-text variable-in-sed-or-awk read-a-yaml-file url-encode read-a-file-into-a-variable insert-a-line-after-another email-addresses-out-of-a-text text-out-of-html remove-an-item-from-a-list |
| Files and folders | find-files-with-a-text rename-many-files replace-text-in-many-files delete-old-files count-files biggest-files-and-folders compare-two-folders find-duplicate-files show-line-number-n delete-lines remove-duplicate-lines add-a-line-at-the-top add-a-line-once change-a-setting-in-a-file windows-line-endings is-the-folder-empty file-of-a-certain-size copy-without-some-files newest-file unpack-any-archive list-only-folders delete-a-file-with-a-strange-name recover-a-deleted-file count-how-often write-a-file-with-sudo files-changed-recently open-a-file-from-the-terminal convert-pictures convert-audio-and-video work-with-pdfs list-files-with-full-paths delete-all-files-except-one empty-a-folder move-files-up-one-folder protect-a-file-with-a-password |
| Inside a script | catch-an-error folder-of-the-script ask-yes-or-no answer-questions-automatically ask-for-a-password is-a-command-installed am-i-root print-in-colour show-progress try-again-when-it-fails write-a-log only-one-copy-at-a-time screen-and-file-at-once read-a-settings-file fill-in-a-template keep-passwords-out-of-scripts a-command-in-a-variable loop-up-to-a-variable measure-the-time repeat-every-few-seconds run-on-several-servers send-a-message-when-it-fails tell-me-when-it-is-done run-a-script-from-anywhere press-any-key menu-with-windows check-the-arguments |
| Numbers and dates | calculate-with-decimals round-a-number largest-and-smallest sum-a-column compare-versions make-a-password yesterdays-date days-between-two-dates date-in-a-file-name timestamp-to-date hexadecimal-and-binary calculate-a-percentage seconds-to-hours-and-minutes weekday-of-a-date last-day-of-the-month |
| Programs and the machine | leave-vim is-the-clock-right which-linux-is-this which-shell-am-i-using terminal-shows-garbage copy-to-the-clipboard type-special-characters set-a-variable-for-good change-the-prompt is-a-program-running stop-a-program-by-name keep-running-after-logout run-at-startup forgotten-password is-the-disk-failing upgrade-to-a-new-ubuntu react-when-a-file-changes change-the-default-editor check-disk-space-in-a-script pick-a-column stop-a-program-that-hangs list-all-users add-swap use-a-bigger-disk install-updates-automatically hold-or-downgrade-a-package was-my-server-hacked set-the-time-zone what-hardware-is-this what-uses-the-memory list-installed-packages newer-version-of-a-program |
| Network | my-ip-address change-the-dns-server how-fast-is-the-network set-a-fixed-ip-address what-uses-this-port is-the-website-up wait-until-a-port-answers send-json-with-curl download-many-files a-small-web-server use-port-80-without-root use-a-proxy when-does-a-certificate-expire send-an-email shortcuts-for-ssh stop-password-guessing-on-ssh |
