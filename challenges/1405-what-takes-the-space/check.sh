# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the name of the folder into the answer box first."
[[ $given != *$'\n'* ]] || fail "Enter only one name."
# The path, or the whole line that du prints, is fine as well.
name=${given%/}
if [[ $name == */srv/team/?* ]]; then name=${name#*/srv/team/} name=${name%%/*}; fi
name=${name##*[/[:space:]]}
name=${name,,}
[[ ! $name =~ ^[0-9.]+[kmg]?$ ]] || fail "$given is a size. Enter the name of the folder it belongs to."
case $name in
  mei) pass "Mei, with 1.3M: the videos for the fair. Thandiwe can now ask the right person, and kindly." ;;
  oskar) fail "Oskar has the largest single file, and 940 is the largest number in the list. But it is 940K, and there are folders with more than 1M." ;;
  luis) fail "Luis has 1.1M, which is a lot. But one folder is even larger." ;;
  carla) fail "Carla has 96K. Sorted as text, a 9 comes after everything else, but others have much more." ;;
  farida) fail "Farida has the most files, but they are all small." ;;
  videos | raw | cut | for-the-fair | website | old | new | orders | fonts | pictures) fail "$name is a part of one person's folder. Enter the name of the person." ;;
esac
[[ -n $name && -d /srv/team/$name ]] || fail "There is no folder with the name $name in /srv/team."
fail "Others use much more than ${name^}. Let du add up every folder, and put the sizes in order."
