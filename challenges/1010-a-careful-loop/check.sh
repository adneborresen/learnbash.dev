# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script fix-endings.sh executable

# The letters for the check: each name is awkward in its own way.
# shellcheck disable=SC2016,SC1003 # runs in the copy of the home folder
seconds=10 prepare='rm -rf "new mail"; mkdir -p "new mail/from abroad"; cd "new mail"
  echo 1 > plain.TXT; echo 2 > "two  big spaces.TXT"; echo 3 > "from abroad/C:\temp\new.TXT"
  echo 4 > "from abroad/"$'\''line\nbreak.TXT'\''; echo 5 > "from abroad/50% off *.TXT"
  echo 6 > list.txt; echo 7 > "old list.TXT.bak"; cd ..' run_script fix-endings.sh "new mail"
cd "$sandbox/new mail" 2>/dev/null || fail "After ./fix-endings.sh \"new mail\", the folder itself is gone."
first=${err%%$'\n'*}
said="${first:+ The script said: ${first#*fix-endings.sh: }}"

# renamed NAME CONTENT: NAME.TXT is now NAME.txt, and still has the same content.
renamed() { [ ! -e "$1.TXT" ] && [ -f "$1.txt" ] && [ "$(< "$1.txt")" = "$2" ]; }

renamed plain 1 || fail "plain.TXT should be called plain.txt after ./fix-endings.sh \"new mail\". It isn't.$said"
renamed "two  big spaces" 2 || fail "A letter with spaces in its name wasn't renamed: \"two  big spaces.TXT\".$said"
renamed "from abroad/50% off *" 5 || fail "\"50% off *.TXT\" in the folder \"from abroad\" wasn't renamed.$said"
renamed 'from abroad/C:\temp\new' 3 || fail "A letter with a backslash in its name wasn't renamed: \"C:\\temp\\new.TXT\".$said"
renamed $'from abroad/line\nbreak' 4 || fail "Spaces and backslashes are no problem any more. But the letter with a line break in its name wasn't renamed.$said"
{ [ -f list.txt ] && [ -f "old list.TXT.bak" ]; } || fail "All letters are renamed, but another file is gone: list.txt or \"old list.TXT.bak\". Only names that end in .TXT should change."
count=$(find . -type f -printf x | wc -c)
[ "$count" = 7 ] || fail "All letters are renamed, but the script also left something new in the folder."

# shellcheck disable=SC2016
prepare='mkdir "  spring"; echo 8 > "  spring/1.TXT"' run_script --again fix-endings.sh "  spring"
cd "$sandbox" || exit 1
renamed "  spring/1" 8 || fail "It works for all of these letters. But in a folder whose name begins with spaces, nothing was renamed: read has removed the spaces."
pass "Spaces, backslashes, even a line break: every letter was renamed, and nothing else was touched."
