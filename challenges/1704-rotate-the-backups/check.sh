# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script rotate.sh executable
shopt -s nullglob dotglob
in_tmp=(/tmp/*)
today=$(date +%F)

# One run for all calls. After each one, the names in ~/backups go into .N.list.
# All older backups have the same time, as after copying them from another disk.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='shopt -s nullglob dotglob
  n=0
  try() {
    ./rotate.sh "$@" > .$n.out 2> .$n.err; echo $? > .$n.status
    names=(backups/*); printf "%s\n" "${names[@]##*/}" > .$n.list; n=$((n + 1))
  }
  rm -rf backups; mkdir -p "shop/wine list/red" menus
  echo first > "shop/wine list/red/rioja.txt"; echo hidden > "shop/wine list/.order"; echo soup > menus/monday.txt
  try menus 5
  : > backups/keep.tar.gz
  : | tee backups/"wine list-2024-12-30.tar.gz" backups/"wine list-2025-02-"{09,10}.tar.gz backups/"wine list-2024-02-28.tar.gz" \
    backups/"wine list-old-2024-01-01.tar.gz" backups/"wine list-from-rosa.tar.gz" backups/"my wine list-2024-01-01.tar.gz" \
    backups/"wine list-2024-01-01.txt"
  touch -d "2025-03-01 12:00" backups/*
  try "shop/wine list/" 3
  echo second > "shop/wine list/red/rioja.txt"; try "shop/wine list" 3
  echo third > "shop/wine list/red/rioja.txt"; echo locked > "shop/wine list/white.txt"; chmod 000 "shop/wine list/white.txt"
  cat "backups/wine list-$(date +%F).tar.gz" > .good; try "shop/wine list" 1
  try menus 0; try menus three; try menus; try cellar 3' seconds=25 run_script rotate.sh menus 3 4
names=("$sandbox"/backups/*)
printf '%s\n' "${names[@]##*/}" > "$sandbox/.8.list"
printf '%s' "$err" > "$sandbox/.8.err"
echo "$status" > "$sandbox/.8.status"
[ "$(date +%F)" = "$today" ] || fail "Midnight has just passed, and with it the day in the names. Press Check again."
load() { # load N: the results of that call
  err=$(<"$sandbox/.$1.err") status=$(<"$sandbox/.$1.status")
  mapfile -t names < "$sandbox/.$1.list"
  complaint=${err%%$'\n'*}
  complaint=${complaint:+  On the error output: ${complaint#*rotate.sh: }}
}
has() { [[ $'\n'$(<"$sandbox/.$1.list")$'\n' == *$'\n'"$2"$'\n'* ]]; } # has N NAME
packed() { tar -tzf "$1" 2> /dev/null | sed 's|^\./||; s|/$||; /^$/d' | sort; } # names in an archive

load 0
archive=menus-$today.tar.gz
[ "$status" = 0 ] || fail "There is no folder ~/backups yet, and ./rotate.sh menus 5 ends with status $status. It should make the folder and the first backup.$complaint"
has 0 "$archive" || fail "After ./rotate.sh menus 5 there should be ~/backups/$archive. In ~/backups there is: ${names[*]:-nothing}$complaint"
[ "${#names[@]}" = 1 ] || fail "After the first backup of a folder, there is more in ~/backups than the backup: ${names[*]}"

load 1
call='./rotate.sh "shop/wine list/" 3'
archive="wine list-$today.tar.gz"
[ "$status" = 0 ] || fail "$call ends with status $status. It should be 0.$complaint"
has 1 "$archive" || fail "After $call there should be ~/backups/$archive. It isn't there.$complaint"
for name in "wine list-old-2024-01-01.tar.gz" "wine list-from-rosa.tar.gz" "my wine list-2024-01-01.tar.gz" "wine list-2024-01-01.txt" keep.tar.gz "menus-$today.tar.gz"; do
  has 1 "$name" || fail "$call has deleted ~/backups/$name. That isn't a backup of the folder \"wine list\"."
done
for name in "wine list-2025-02-10.tar.gz" "wine list-2025-02-09.tar.gz"; do
  has 1 "$name" || fail "There were backups of \"wine list\" from two days in 2024 and two in 2025. After $call, the three newest should be left, and $name is one of them. It is gone. All files there have the same time, so only their names tell how old they are. And some only look like backups of this folder."
done
for name in "wine list-2024-12-30.tar.gz" "wine list-2024-02-28.tar.gz"; do
  ! has 1 "$name" || fail "After $call, today's backup and the two from 2025 should be left. But $name is still there."
done
[ "${#names[@]}" = 9 ] || fail "After $call, there is something else in ~/backups. It holds: ${names[*]}"

list=$(packed "$sandbox/backups/$archive")
want=$'wine list\nwine list/.order\nwine list/red\nwine list/red/rioja.txt'
[ -n "$list" ] || fail "~/backups/$archive isn't an archive that tar -tzf can read."
[ "$list" = "$want" ] || fail "The archive of \"shop/wine list/\" should hold the folder \"wine list\" and all that is in it, also the hidden file. It holds: ${list//$'\n'/, }"

load 2
[ "$status" = 0 ] || fail "The second backup on the same day ends with status $status. It should be 0.$complaint"
[ "$(tar -xzOf "$sandbox/.good" --wildcards '*rioja.txt' 2> /dev/null)" = second ] || fail "A file has changed, and the folder is backed up again on the same day. The archive still has the old contents."
[ "$(<"$sandbox/.2.list")" = "$(<"$sandbox/.1.list")" ] || fail "After a second backup on the same day, the same backups should be left as after the first. Now ~/backups holds: ${names[*]}"

load 3
[ "$status" != 0 ] || fail "One file in the folder can't be read, so the backup isn't complete. But the script ends with status 0."
for name in "wine list-2025-02-10.tar.gz" "$archive"; do
  has 3 "$name" || fail "One file in the folder can't be read, so there is no new backup. But the script has deleted an older one: $name"
done
[ "$(<"$sandbox/.3.list")" = "$(<"$sandbox/.2.list")" ] || fail "One file in the folder can't be read, so there is no new backup. ~/backups should be as before. Now it holds: ${names[*]}"

cmp -s "$sandbox/.good" "$sandbox/backups/$archive" || fail "One file in the folder can't be read. The script has replaced today's earlier backup, which was complete, with one that isn't."


# refused N CALL WHY
refused() {
  local name before
  load "$1"
  mapfile -t before < "$sandbox/.3.list"
  for name in "${before[@]}"; do
    has "$1" "$name" || fail "$3, but $2 deletes ~/backups/$name."
  done
  [ "${#names[@]}" = "${#before[@]}" ] || fail "$3, but $2 leaves something new in ~/backups. It holds: ${names[*]}"
  [[ $err == *[Uu]sage:*"rotate.sh FOLDER NUMBER"* ]] || fail "$3, so $2 should print on the error output: Usage: ./rotate.sh FOLDER NUMBER  It printed: ${err:-nothing}"
  [ "$status" = 2 ] || fail "$3. $2 says so, but the exit status is $status. It should be 2."
}
refused 4 "./rotate.sh menus 0" "The number of backups to keep is 1 or more"
refused 5 "./rotate.sh menus three" "\"three\" isn't a whole number"
refused 6 "./rotate.sh menus" "The number is missing"
refused 7 "./rotate.sh cellar 3" "There is no folder cellar"
refused 8 "./rotate.sh menus 3 4" "There is one argument too many"

for file in /tmp/*; do
  [[ " ${in_tmp[*]} " == *" $file "* ]] || { rm -rf "$file"; fail "All backups are right, but the script leaves a scratch file behind: $file"; }
done
pass "Always the newest ones, never half a backup, and the disk stays as full as you want it."
