# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script archive-invoices.sh executable

# try NAME...: puts invoices with these names into an empty inbox, next to things that stay.
try() {
  local name last there
  printf -v names '%q ' "$@"
  prepare="rm -rf inbox archive; mkdir -p archive 'inbox/old scans' inbox/scans.pdf
echo scan > 'inbox/old scans/page 1.pdf'; echo note > 'inbox/to do.txt'; echo table > inbox/prices.pdf.csv
for name in $names; do echo \"invoice \$name\" > \"inbox/\$name\"; done" seconds=15 run_script archive-invoices.sh
  for name in "$@"; do
    { [ -f "$sandbox/archive/$name" ] && [ "$(< "$sandbox/archive/$name")" = "invoice $name" ]; } ||
      fail "With an invoice called \"$name\" in ~/inbox, the script didn't bring it to ~/archive.${err:+ It said: ${err%%$'\n'*}}"
    [ ! -e "$sandbox/inbox/$name" ] || fail "\"$name\" is in ~/archive now, but still in ~/inbox as well."
  done
  for name in "to do.txt" prices.pdf.csv "old scans/page 1.pdf"; do
    [ -f "$sandbox/inbox/$name" ] || fail "The script also took \"$name\" out of ~/inbox. Only invoices (*.pdf) that lie directly in ~/inbox should go."
  done
  [ -d "$sandbox/inbox/scans.pdf" ] || fail "The script also took a folder out of ~/inbox, called scans.pdf. Folders should stay, whatever their names are."
  there=$(find "$sandbox/archive" -mindepth 1 | grep -c .)
  [ "$there" = $# ] || fail "With $# invoices in ~/inbox, there are $there entries in ~/archive afterwards."
  last=${out##*$'\n'}
  [ "$last" = "Archived: $#" ] || fail "With $# invoices, the last line should be: Archived: $#  It was: ${last:-empty}"
}

try 2026-130.pdf "blue mug (3).pdf" "Berg & Sons.pdf" Sons.pdf "[final] price list.pdf" list.pdf
try "phone  bill.pdf" " starts with a space.pdf" "ends with one .pdf" "what is this *.pdf" "say \"hello\".pdf" "it's late.pdf" -v.pdf

# An empty inbox isn't an error.
prepare="rm -rf inbox archive; mkdir inbox archive" run_script archive-invoices.sh
last=${out##*$'\n'}
[ "$last" = "Archived: 0" ] || fail "With an empty inbox, the last line should be: Archived: 0  It was: ${last:-empty}"
pass "Every invoice gets into the archive, whatever it's called."
