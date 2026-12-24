# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
given=${given#/srv/}
case ${given,,} in
  contracts) pass "Ngozi is in contracts and Tamar isn't. Now the administrator knows what to add." ;;
  "") fail "Type the name of the group into the answer box first." ;;
  ngozi | tamar) fail "$given is a user, and the group with the same name is a personal one. Look at the other groups." ;;
  stock) fail "It's the other way round: Tamar is still in stock from her old job, and Ngozi isn't. Look for a group that Tamar lacks." ;;
  buying | calendar | printing) fail "Both Ngozi and Tamar are in ${given,,} already. Look for a group that only Ngozi has." ;;
  vans | bruno) fail "Neither Ngozi nor Tamar is in ${given,,}. Look for a group that only Ngozi has." ;;
  learner) fail "learner is you. Ask the same question about ngozi and about tamar." ;;
  suppliers | orders | shelves | trips | delivery-notes) fail "${given,,} is a folder in /srv. The answer is the name of a group." ;;
  1104) fail "1104 is the number of the group. Its name stands behind it, in brackets." ;;
  *contracts*) fail "That's the right line. Enter just the name of the group, with nothing before or after it." ;;
esac
fail "\"${given:0:40}\" isn't the group. Compare the groups of ngozi with those of tamar, and enter one name."
