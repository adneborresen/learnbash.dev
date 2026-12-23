# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
[ -d manuals ] || fail "The folder ~/manuals is gone. Press Reset to get it back."
declare -A mode=() kind=()
while IFS=$'\t' read -r type permissions path; do
  mode[/$path]=$permissions kind[/$path]=$type
done < <(find manuals -printf '%y\t%m\t%P\n')

runnable=() locked=() other=() gone=()
while IFS=$'\t' read -r type path; do
  permissions=${mode[/$path]-}
  if [ -z "$permissions" ] || [ "${kind[/$path]}" != "$type" ]; then
    gone+=("$path")
  elif [ "$type" = d ]; then
    [ "$permissions" = 755 ] || locked+=("~/manuals${path:+/$path}")
  elif ((8#$permissions & 8#111)); then
    runnable+=("$path")
  elif [ "$permissions" != 644 ]; then
    other+=("$path")
  fi
done < "$EXPECTED/things.txt"

if ((${#gone[@]} > 0)); then fail "Something is missing in ~/manuals: ${gone[0]}. Press Reset to get it back."; fi
if ((${#locked[@]} > 0)); then
  what="${#locked[@]} folders have other permissions than before, for example ${locked[0]}."
  ((${#locked[@]} == 1)) && what="The folder ${locked[0]} has other permissions than before."
  fail "$what Only the files should change. Press Reset to start again."
fi
((${#runnable[@]} < 24)) || fail "All 24 files still have the execute permission."
((${#runnable[@]} == 0)) || fail "$((24 - ${#runnable[@]})) of 24 files are done. Still with an x, for example: ${runnable[0]}"
((${#other[@]} == 0)) || fail "The x is gone, but ${other[0]} has lost or got another permission too. It should be -rw-r--r-- like before."
pass "24 manuals are documents again, and all the folders still open."
