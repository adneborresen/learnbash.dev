# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh

# 1. The people
nadia=" $(id -nG nadia 2> /dev/null) "
[ "$nadia" != "  " ] || fail "There is no user nadia yet."
IFS=: read -r _ _ _ _ _ home shell < <(getent passwd nadia)
[ "$home:$shell" = /home/nadia:/bin/bash ] || fail "Nadia's account should have the home folder /home/nadia and the shell /bin/bash. In /etc/passwd it says $home and ${shell:-nothing}."
[ "$(stat -c %U /home/nadia 2> /dev/null)" = nadia ] || fail "Nadia has an account, but there is no folder /home/nadia that belongs to her."
lucia=" $(id -nG lucia) " tomasz=" $(id -nG tomasz) "
[[ $tomasz == *" stock "* && $tomasz == *" photos "* ]] || fail "Tomasz was in the groups stock and photos. Now his groups are only:$tomasz"
[[ $lucia == *" photos "* ]] || fail "Lucia was in the group photos, and she isn't any more."
for name in lucia tomasz nadia; do
  [[ ${!name} == *" fair "* ]] || fail "${name^} isn't in the group fair. The groups now:${!name}"
done

# 2. What is there, and 3. what will be there
cd /srv/fair 2> /dev/null || fail "The folder /srv/fair is gone. Press Reset to get it back."
files=(budget.txt notes/electricity.txt notes/hotel.txt "plans/stand 214.txt" plans/posters/list.txt)
cat -- "${files[@]}" 2> /dev/null | cmp -s - "$EXPECTED/files" || fail "A file in /srv/fair has changed or is missing. Press Reset to get it back; only new-note.sh needs a change inside."
unset_bit=""
while IFS='|' read -r number letters group path; do
  here=/srv/fair${path:+/$path} mode=$((8#$number))
  [ "$group" = fair ] || fail "$here belongs to the group $group, not to fair."
  if [ -z "$path" ] && ((mode & 7)); then fail "/srv/fair is $letters, so people outside the group get in as well."; fi
  if [[ $letters == d* ]]; then
    ((~mode & 8#070)) && fail "The folder $here is $letters. The group needs r, w and x there, to add and delete files."
    ((mode & 8#1000)) && fail "The folder $here is $letters. With the ${letters: -1} at the end, only the owner of a file can delete it, not the others in the group."
    ((mode & 8#2000)) || unset_bit=${unset_bit:-$here}
  else
    ((~mode & 8#060)) && fail "$here is $letters, so the group fair can't read and change it."
  fi
done < <(find . -printf '%m|%M|%g|%P\n')
[ -z "$unset_bit" ] || fail "What is there is shared now. But a new file in $unset_bit wouldn't belong to the group fair."

# 4. The notes: Nadia begins one, Tomasz adds to it.
note=/srv/fair/notes/.check.txt
rm -f "$note"
leave_note() {
  # shellcheck disable=SC2016 # expanded by the inner shell
  { timeout 5 su -s /bin/bash "$1" -c 'umask 022; cd / && exec /srv/fair/new-note.sh .check "$1"' -- bash "$2" > /dev/null; } 2>&1
}
problem=$(leave_note nadia "hello  there")
text=$(cat "$note" 2> /dev/null)
if [ "$text" != "nadia: hello  there" ]; then
  rm -f "$note"
  fail "Nadia tried to leave a note with new-note.sh, and it isn't in the folder notes as before.${problem:+ She saw: ${problem%%$'\n'*}}"
fi
letters=$(stat -c %A "$note")
problem=$(leave_note tomasz "and hello from me")
text=$(cat "$note" 2> /dev/null)
rm -f "$note"
[ "$text" != "tomasz: and hello from me" ] ||
  fail "Nadia left a note with new-note.sh. Then Tomasz used the same name, and Nadia's text was gone: the script should add to the note."
[ "$text" = "nadia: hello  there"$'\n'"tomasz: and hello from me" ] ||
  fail "Nadia left a note with new-note.sh. Tomasz tried to add to it, and couldn't: the new file was $letters."
pass "Nadia, Tomasz and Lucia share everything, today and tomorrow, and nobody else gets in."
