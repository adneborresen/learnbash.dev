# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the name of the printer into the answer box first."
# "the loft", "Loft printer" and the whole line from the settings are fine as well.
name=${given,,}
name=${name%[.\"]} name=${name%" printer"} name=${name##*[=[:space:]\"]}
case $name in
  loft) pass "The printer in the loft: no answer last night, 61 labels missing." ;;
  3 | printer.3) fail "3 is the number of the printer. The settings of label-print say which name belongs to it." ;;
  garage | kitchen) fail "$name is in the old copy in your home folder. The program has other settings now, in the place where Linux keeps settings." ;;
  test-*) fail "$name is in a file in /tmp. That was only somebody's experiment: the settings a program uses are somewhere else." ;;
  *-name) fail "$name is in the example in /usr/share. The settings a program really uses are somewhere else." ;;
  4 | printer.4 | office) fail "Printer 4 in the office didn't answer either, but that was three days ago. Look at the last lines of the log." ;;
  cellar) fail "Printer 2 in the cellar was slow, but it answered in the end. Look for the ERROR of last night." ;;
  counter) fail "Printer 1 at the counter has printed all its labels. Look for the ERROR of last night." ;;
esac
fail "There is no printer with the name \"${given%%$'\n'*}\" in the settings of label-print."
