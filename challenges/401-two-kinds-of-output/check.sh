# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
unchanged nightly.sh || fail "~/nightly.sh was changed. Press Reset to get the original back; the task needs only the way you run it."

lines_of() { grep -cxFf "$EXPECTED/$1" "$2"; } # how many lines of FILE are results / errors

for file in totals.txt problems.txt; do
  [ ! -d "$file" ] || fail "~/$file should be a file, not a folder."
done
if [ ! -e totals.txt ] && [ ! -e problems.txt ]; then
  fail "Neither ~/totals.txt nor ~/problems.txt exists yet."
fi
if same_text totals.txt "$EXPECTED/errors" && same_text problems.txt "$EXPECTED/results"; then
  fail "The streams are separated, but the other way round: the counts belong in ~/totals.txt, the error messages in ~/problems.txt."
fi

[ -e totals.txt ] || fail "~/problems.txt is there, but the counts are missing: there is no ~/totals.txt yet."
if ! same_text totals.txt "$EXPECTED/results"; then
  [ -s totals.txt ] || fail "~/totals.txt is empty: the normal output went somewhere else."
  errors=$(lines_of errors totals.txt)
  [ "$errors" = 0 ] || fail "~/totals.txt contains error messages, $errors of 3. Only the normal output belongs there."
  [ "$(lines_of results totals.txt)" -le 7 ] || fail "~/totals.txt has the counts of more than one run: $(grep -c '' totals.txt) lines instead of 7. A single > replaces what is in the file."
  fail "~/totals.txt should have exactly the 7 lines of normal output. $(lines_of results totals.txt) of its $(grep -c '' totals.txt) lines are right."
fi

[ -e problems.txt ] || fail "The counts are saved in ~/totals.txt. The error messages are not: there is no ~/problems.txt yet."
if ! same_text problems.txt "$EXPECTED/errors"; then
  [ -s problems.txt ] || fail "~/problems.txt is empty: the error messages went somewhere else, probably to your screen."
  results=$(lines_of results problems.txt)
  [ "$results" = 0 ] || fail "~/problems.txt contains normal output, $results of 7 lines. Only the error messages belong there."
  [ "$(lines_of errors problems.txt)" -le 3 ] || fail "~/problems.txt has the error messages of more than one run: $(grep -c '' problems.txt) lines instead of 3. A single arrow, 2>, replaces what is in the file."
  fail "~/problems.txt should have exactly the 3 error messages, as the script prints them. $(lines_of errors problems.txt) of its $(grep -c '' problems.txt) lines are right."
fi
pass "Separated: 7 lines for Nia, 3 error messages for Marek."
