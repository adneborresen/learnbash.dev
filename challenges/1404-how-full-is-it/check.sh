# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
# The percent sign may be there or not.
ANSWER=$(answer_trimmed)
ANSWER=${ANSWER%\%}
given=$(number_answer) || fail "$given"
[ "$given" = 93 ] && pass "93 percent, and only 72K are left. Rosa's pictures need another place, or some of the old ones have to go."

# Whose number is it?
disks=$(df --output=pcent,target | awk -v used="$given%" '$1 == used { printf "%s%s", sep, $2; sep = " and " }')
case $disks in
  "") ;;
  */srv/media*) fail "$given percent is right for /srv/media, where the films are. But another disk is attached further down, at /srv/media/products." ;;
  /srv/backup) fail "$given percent is right for the fullest disk, /srv/backup. The scarves aren't on that one." ;;
  *) fail "$given percent is right for $disks. The scarves are on another disk." ;;
esac
fail "No disk is $given percent full. Look at the column Use% in the line for the disk that the folder scarves is on."
