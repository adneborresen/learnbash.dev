# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged show-line.sh || fail "~/show-line.sh has changed. Press Reset to get it back; only ~/show.sh needs a change."
need_script show.sh executable

# Sets $display and $lines to what is on the display after the run.
look_at_display() {
  display=""
  [ ! -f "$sandbox/display.txt" ] || display=$(<"$sandbox/display.txt")
  mapfile -t lines <<<"$display"
}

# A notice whose last line has no new line at its end.
prepare='rm -f display.txt
  printf "%s\n" "Van 2" "" "  Load from the \\\\left\\new side" "    then lock it" > "late notice.txt"
  printf "Thank you" >> "late notice.txt"' seconds=12 run_script show.sh "late notice.txt"
look_at_display
want=$'[Van 2]\n[]\n[  Load from the \\\\left\\new side]\n[    then lock it]\n[Thank you]'
if [ "$display" != "$want" ]; then
  complaint=${err%%$'\n'*}
  [ -n "$display" ] || fail "After ./show.sh \"late notice.txt\", nothing is on the display.${complaint:+  The first error message: ${complaint#*show.sh: }}"
  [ "${lines[0]}" != "[Van]" ] || fail "The display shows one word on each line: [Van], then [2]. It should show one line of the file on each."
  [[ ${lines[0]} == *"]" ]] || fail "The whole notice went to ~/show-line.sh in one go. It should run once for every line."
  [[ $display != *$'\n[then lock it]'* ]] || fail "The spaces at the beginning of a line are lost: \"    then lock it\" became ${lines[3]}"
  [[ $display != *'  Load from'* || $display == *'\\left\new'* ]] || fail "The backslashes got lost: \"  Load from the \\\\left\\new side\" became ${lines[2]}"
  [ "$display"$'\n[Thank you]' != "$want" ] || fail "The last line of the notice, \"Thank you\", isn't on the display. This file has no new line after its last line."
  [[ ${lines[1]} != "[  Load from"* ]] || fail "The second line of the notice is empty. On the display, the empty line is missing."
  [ "${#lines[@]}" = 5 ] || fail "The notice has 5 lines, but the display has ${#lines[@]}. The first is ${lines[0]}"
  fail "The display has 5 lines, but not the same text as the file. The last one is ${lines[4]}"
fi

# An ordinary one, with a single line.
prepare='rm -f display.txt; echo " Shift: 2" > shift.txt' seconds=12 run_script show.sh shift.txt
look_at_display
[ "$display" = "[ Shift: 2]" ] || {
  [ "$display" != $'[ Shift: 2]\n[]' ] || fail "A file that does end with a new line now gets an empty line too many on the display."
  fail "It works for a long notice. For a file with the single line \" Shift: 2\", the display shows: ${display//$'\n'/ }"
}
pass "Every line arrives as it was written, from the first to the last."
