# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME/catalogue" 2> /dev/null || fail "The folder ~/catalogue is gone. Press Reset to get it back."
files=(texts/{hammocks,tents}.txt prices/{camping,garden}.txt photos/{hammock,tent-blue}.jpg)
cat -- "${files[@]}" 2> /dev/null | cmp -s - "$EXPECTED/files" ||
  fail "A file in ~/catalogue has changed or is missing. Press Reset to get it back; only the three folders need work."

works=0 problem="" file_changed=""
while read -r number letters name; do
  owner=$((8#$number / 64 % 8)) everyone=$((8#$number % 64)) this=""
  case $name in
    texts | prices | photos)
      if ((everyone)); then this="is $letters now, so other people get in as well. Only you need access."
      elif ! ((owner & 1)); then this="is $letters: without x, you can't go in or open anything inside."
      elif ! ((owner & 4)); then this="is $letters: without r, you can't list the names in it."
      elif ! ((owner & 2)); then this="is $letters: without w, you can't add or delete a file in it."
      fi
      if [ -z "$this" ]; then works=$((works + 1)); else problem=${problem:-"~/catalogue/$name $this"}; fi ;;
    .) ((everyone & 8#22)) && fail "~/catalogue itself is $letters now, so other people can rename or delete the folders in it." ;;
    *) [ "$number" = 644 ] || file_changed=${file_changed:-"~/catalogue/$name is $letters now"} ;;
  esac
done < <(stat -c '%a %A %n' -- texts prices photos "${files[@]}" .)

[ -z "$problem" ] || fail "Working so far: $works of 3 folders. $problem"
[ -z "$file_changed" ] || fail "The folders are right, but $file_changed, and it was -rw-r--r--. Give the files their number 644 back, or press Reset and change only the three folders."
pass "All three folders are drwx------: you can list, open, add and delete, and nobody else gets in."
