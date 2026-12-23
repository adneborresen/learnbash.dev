# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged guests.txt card-sheet.sh ||
  fail "~/guests.txt or ~/card-sheet.sh has changed. Press Reset to get them back; only ~/cards.sh needs a change."
need_script cards.sh executable

guests=("Amina Diallo" "Jo  van den Berg *" "Hiro" "Ana Lucia Moreira Santos *" "Tom O'Brien" "Kiri Te Rangi")
prepare='printf "Amina Diallo\nJo  van den Berg *\nHiro\nAna Lucia Moreira Santos *\nTom O'\''Brien\nKiri Te Rangi" > guests.txt' \
  seconds=20 run_script cards.sh
mapfile -t got <<<"$out"
for ((i = 0; i < 8; i++)); do
  case $i in
    0) line="--- sheet 1 ---" ;;
    7) line="Guests: 6" ;;
    *) line="[ ${guests[i - 1]} ]" ;;
  esac
  [ "${got[i]-}" != "$line" ] || continue
  [ "${got[i]-}" != "[ ${guests[i - 1]}" ] || [ "${got[i + 1]-}" != " ]" ] ||
    fail "The line break at the end of a line is still in each item, so the ] is on the next line. mapfile can leave it out."
  [ "$i" -lt 2 ] || [ "${got[i]-}" != "--- sheet 1 ---" ] ||
    fail "Every card is on a sheet of its own. Give all the names to ~/card-sheet.sh in a single run."
  [ "$i" != 6 ] || [ "${got[i]-}" != "Guests: 5" ] ||
    fail "The list has 6 guests, but the script found 5. The last line has no line break at its end. It counts, too."
  fail "With a list of 6 other guests, line $((i + 1)) should be: $line  It is: ${got[i]:-empty}${err:+  Bash says: ${err%%$'\n'*}}"
done
[ "${#got[@]}" = 8 ] || fail "With 6 guests there should be 8 lines. After them came: ${got[8]:-an empty line}"
pass "One line, one guest, one card, and all of them on one sheet."
