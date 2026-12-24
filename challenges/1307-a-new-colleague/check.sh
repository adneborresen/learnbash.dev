# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh

# Oscar first: the groups he had, and then the new one.
oscar=" $(id -nG oscar 2> /dev/null) "
[ "$oscar" != "  " ] || fail "The user oscar is gone. Press Reset to get him back."
aylin=" $(id -nG aylin 2> /dev/null) "
lost=""
for group in oscar stock vans; do [[ $oscar == *" $group "* ]] || lost+=" $group"; done
[ -z "$lost" ] || fail "Oscar isn't in these groups any more:$lost. He still needs them. Put him back, and keep what he has when you add a group."

[ "$aylin" != "  " ] || fail "There is no user aylin yet."
IFS=: read -r _ _ number _ _ home shell < <(getent passwd aylin)
((number >= 1000)) || fail "Aylin has the user number $number. That's one for programs: people begin at 1000. Remove the account and its folder with sudo userdel -r aylin, and create it again."
[ "$home" = /home/aylin ] || fail "Aylin's home folder should be /home/aylin. In /etc/passwd it says $home."
[ -d /home/aylin ] || fail "There is a user aylin now, but no folder /home/aylin. Useradd only creates it when you ask for it."
owner=$(stat -c %U /home/aylin)
[ "$owner" != UNKNOWN ] || fail "The folder /home/aylin is left over from an account that is gone, so it belongs to nobody now. It should belong to aylin."
[ "$owner" = aylin ] || fail "The folder /home/aylin belongs to $owner, so Aylin can't save anything in her own home folder."
[ "$shell" = /bin/bash ] || fail "Aylin's shell should be /bin/bash. In /etc/passwd it says ${shell:-nothing}."
[[ $aylin == *" service "* ]] || fail "Aylin has an account and a home folder, but she isn't in the group service yet. Her groups:$aylin"
[[ $oscar == *" service "* ]] || fail "Aylin is all set. Oscar isn't in the group service yet. His groups:$oscar"
[[ " $(id -nG esi) " == *" service "* ]] || fail "Aylin and Oscar are in the group service, but Esi, who was in it before, isn't any more."
pass "Aylin can start, and Oscar is in service, stock and vans."
