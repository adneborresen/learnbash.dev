# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the name of the damaged file into the answer box first."
[[ $given != *$'\n'* ]] || fail "Enter only one name. Exactly one file is damaged."
# The path, or a whole line that sha256sum prints, is fine as well.
name=${given%%:*}
name=${name##*[/[:space:]]}
case $name in
  books-2021.csv) pass "books-2021.csv: a single digit is wrong, and no error message ever said so. Bilal can still get it from another copy." ;;
  books-2021 | 2021) fail "Enter the whole name of the file, with its ending." ;;
  books-2023.csv) fail "books-2023.csv has been saved again in November, but its contents are the same as in January. The date doesn't show the damage." ;;
  books-20[12][0-9].csv)
    [ -f "$LEARNER_HOME/books/$name" ] || fail "There is no file $name in ~/books."
    fail "$name still has the checksum from January, so it is intact. Were you in the folder ~/books when you compared? Otherwise the files aren't even found." ;;
  notes.txt | SHA256SUMS) fail "$name isn't one of the files in the list. The damaged file has the books of one year." ;;
esac
fail "There is no file $name in ~/books. Enter the name of one of the files with the books."
