# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged tools/orders-today tools/orders.txt || fail "Something in ~/tools has changed. Press Reset to get it back: the shop's commands themselves are fine."

# One new terminal, and another Bash started inside it, which reads ~/.bashrc once more.
# shellcheck disable=SC2016 # runs in the new terminal
seen=$(in_new_terminal 'for name in ls cat nano grep sed less find sort crontab; do type -P "$name" > /dev/null || echo "missing: $name"; done
cd /
orders-today
alias ls lt
/bin/bash -ic "type -P ls nano; type -t orders-today; true" | while read -r found; do echo "again: $found"; done
echo "end of the test"')
[[ $seen == *"end of the test"* ]] || fail "A new terminal closes again at once. Is there an exit or an error in the startup files?"
missing=$(grep -m 1 '^missing: ' <<<"$seen")
[ -z "$missing" ] || fail "In a new terminal, ${missing#missing: } is still an unknown command."
[[ $seen == *"Orders today: 5"* ]] || fail "The ordinary commands are back, but in a new terminal orders-today is an unknown command now. (The check tried it in the folder /.)"
[ "$(grep -c '^again: ' <<<"$seen")" = 3 ] || fail "A new terminal is fine, but a second bash started inside it has lost its commands again."
[[ $seen == *"ls --color"* && $seen == *"ls -ltr"* ]] || fail "The commands work, but other settings from the startup files, such as the alias lt, are gone. Press Reset and change only what is wrong."
pass "Every new terminal finds its commands again, the shop's own included."
