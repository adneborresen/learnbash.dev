# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script sort-messages.sh executable

# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf messages refunds; mkdir messages refunds
  for name in "-v" "-- hello.txt" "-big parcel-.txt" "order 7.txt"; do echo "my refund" > "messages/$name"; done
  for name in "-r" "-opening hours.txt" "a mug.txt"; do echo "hello" > "messages/$name"; done' run_script sort-messages.sh
complaint=${err%%$'\n'*}
shopt -s nullglob dotglob

[ -f "$sandbox/refunds/order 7.txt" ] || fail "\"order 7.txt\" is about a refund, but it isn't in ~/refunds. The script should still handle ordinary names.${complaint:+ Bash says: ${complaint#*sort-messages.sh: }}"
[ ! -e "$sandbox/refunds/a mug.txt" ] || fail "\"a mug.txt\" isn't about a refund, but it ended up in ~/refunds."

moved=0
for name in "-v" "-- hello.txt" "-big parcel-.txt"; do
  if [ -f "$sandbox/refunds/$name" ]; then
    moved=$((moved + 1))
  elif [ -f "$sandbox/messages/$name" ]; then
    left=${left:-$name}
  else
    lost=${lost:-$name}
  fi
done
[ -z "${lost-}" ] || fail "\"$lost\" is neither in ~/messages nor under that name in ~/refunds. The messages should keep their names."
if [ -n "${left-}" ]; then
  fail "$moved of 3 messages about a refund whose names begin with a dash were moved. \"$left\" is still in ~/messages.${complaint:+ The first complaint: $complaint}"
fi
for name in "-r" "-opening hours.txt"; do
  [ ! -e "$sandbox/refunds/$name" ] || fail "The message \"$name\" isn't about a refund, but it ended up in ~/refunds. grep took its name for an option and searched somewhere else."
done
files=("$sandbox"/messages/* "$sandbox"/refunds/*)
((${#files[@]} == 7)) || fail "There were 7 messages, and now there are ${#files[@]}. None should be lost or copied."
pass "Whatever customers write in the subject line, it is only a name now."
