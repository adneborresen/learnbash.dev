# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
public=$LEARNER_HOME/public.txt agenda=$LEARNER_HOME/agenda.txt original=$EXPECTED/minutes.txt
unchanged minutes.txt || fail "~/minutes.txt has changed. Press Reset to get it back, and save the results in the two new files."
for file in public.txt agenda.txt; do
  [ -e "$LEARNER_HOME/$file" ] || fail "There is no ~/$file yet."
  [ -f "$LEARNER_HOME/$file" ] || fail "~/$file should be a file."
  [ -s "$LEARNER_HOME/$file" ] || fail "~/$file is empty. If you use -n, sed only prints what you tell it to print, with p."
done

if ! same_text "$public" "$EXPECTED/public.txt"; then
  n=$(grep -c '^INTERNAL:' "$public") && fail "~/public.txt still has $n of the 6 lines that begin with INTERNAL."
  line=$(grep -vxFf "$public" "$EXPECTED/public.txt" | head -n 1)
  case $line in
    "") ;;
    *INTERNAL*) fail "This line is missing from ~/public.txt: \"$line\" The word is in it, but the line doesn't begin with it." ;;
    INTERNATIONAL*) fail "This line is missing from ~/public.txt: \"$line\" It doesn't begin with INTERNAL, only with something similar." ;;
    *) fail "This line is missing from ~/public.txt, although it doesn't begin with INTERNAL: \"$line\"" ;;
  esac
  line=$(grep -vxFf "$original" "$public" | head -n 1)
  [ -z "$line" ] || fail "~/public.txt has a line that isn't in the minutes: \"$line\""
  fail "~/public.txt has $(wc -l < "$public") lines. It should have 37: every line that doesn't begin with INTERNAL, the empty ones too, once and in the same order."
fi

if ! same_text "$agenda" "$EXPECTED/agenda.txt"; then
  n=$(wc -l < "$agenda")
  ((n < 43)) || fail "~/public.txt is right. ~/agenda.txt has $n lines instead of 6. Without -n, sed prints every line, and the chosen ones once more."
  line=$(head -n 1 "$agenda")
  [ "$line" = "1. Opening hours at the end of the year" ] || fail "~/public.txt is right. ~/agenda.txt should begin with line 4 of the minutes, \"1. Opening hours at the end of the year\". It begins with \"$line\"."
  fail "~/public.txt is right. ~/agenda.txt should end with line 9 of the minutes, \"6. Anything else\". It ends with \"$(tail -n 1 "$agenda")\"."
fi
pass "Nothing internal leaves the house, and the agenda is ready for the notice board."
