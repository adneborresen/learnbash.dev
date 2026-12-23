# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged plain-text.sh || fail "~/plain-text.sh has changed. Press Reset to get it back; only ~/save-applications.sh needs a change."
need_script save-applications.sh executable

# A day the script has never seen, two mails, and a plain-text.sh that also notes the
# permissions of the file it is writing to.
# shellcheck disable=SC2016 # expanded in the copy
prepare='rm -rf applications mailbox/*; umask 022
printf "From: a\n\nI am Anh Tran.\n" > "mailbox/anh tran.eml"
printf "From: b\n\nI am Biko.\n" > mailbox/biko.eml
printf "%s\n" "#!/bin/bash" "stat -Lc %A /proc/\$\$/fd/1 >> /home/learner/.seen" "sed 1,/^\$/d \"\$1\"" > plain-text.sh' \
  run_script save-applications.sh "2027-01-04"

folder=$sandbox/applications/2027-01-04
[ -d "$folder" ] || fail "./save-applications.sh 2027-01-04 didn't create the folder ~/applications/2027-01-04.${err:+ It said: ${err%%$'\n'*}}"
if [ "$(cat "$folder/anh tran.txt" "$folder/biko.txt" 2> /dev/null)" != "I am Anh Tran."$'\n'"I am Biko." ]; then
  fail "The texts of the applications don't arrive in the folder for the day any more.${err:+ The script said: ${err%%$'\n'*}}"
fi

problem="" folders=""
while read -r letters path; do
  path=${path%/}
  case $letters in
    drwx------ | -rw-------) ;;
    d*) folders=${folders:-"the folder ~/$path is $letters instead of drwx------"} ;;
    *) problem=${problem:-"the file ~/$path is $letters instead of -rw-------"} ;;
  esac
done < <(find "$sandbox/applications" -printf '%M applications/%P\n')
[ -z "$problem" ] || fail "Started by another program for a new day, $problem."
[ -z "$folders" ] || fail "The new files are closed, but $folders."

seen=$(grep -v '^-rw-------' "$sandbox/.seen" 2> /dev/null)
[[ $seen == -* ]] && fail "In the end the files are closed. But while they were being written, they were ${seen%%$'\n'*}: open to others for a moment."
pass "Whatever the script creates is closed from the first moment on. Jelena doesn't have to think of it any more."
