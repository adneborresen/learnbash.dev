# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/stock.txt
unchanged stock.csv || fail "~/stock.csv has changed. Press Reset to get it back, and save the table as ~/stock.txt."
[ -e "$file" ] || fail "There is no ~/stock.txt yet."
[ -f "$file" ] || fail "~/stock.txt should be a file."
[ -s "$file" ] || fail "~/stock.txt is empty. Was there an error message in the terminal?"
grep -q $'\t' "$file" && fail "~/stock.txt has tabs in it. They don't line up once a value is long. Only spaces should fill the gaps."
grep -q , "$file" && fail "There are still commas in ~/stock.txt, for example: $(grep -m 1 , "$file")"
lines=$(grep -c '' "$file")
[ "$lines" = 9 ] || fail "~/stock.txt has $lines lines. It should have 9, the header and 8 products."

# The header tells where each column starts. Every value has to be exactly there.
problem=$(awk -F , '
  NR == FNR { for (i = 1; i <= NF; i++) value[FNR, i] = $i; columns = NF; next }
  FNR == 1 {
    from = 1
    for (i = 1; i <= columns; i++) {
      at = index(substr($0, from), value[1, i])
      if (!at) { print "The first line should be the header, with Product, Colour, Stock and Shelf."; exit }
      start[i] = from + at - 1
      from = start[i] + length(value[1, i])
    }
    start[columns + 1] = 1000
  }
  {
    for (i = 1; i <= columns; i++) {
      cell = substr($0, start[i], start[i + 1] - start[i])
      gap = i == columns || cell == "" || cell ~ / $/
      sub(/ +$/, "", cell)
      if (cell == value[FNR, i] && gap) continue
      if (value[FNR, i] != "" && index(cell, value[FNR, i]) == 1) print "After \"" value[FNR, i] "\" there should be only spaces, up to the place where the next column starts. Line " FNR ": " $0
      else if (value[FNR, i] == "") print "The " value[FNR, 1] " has no colour, so its place under Colour should be empty. Line " FNR ": " $0
      else print "\"" value[FNR, i] "\" doesn'\''t stand exactly under " value[1, i] ". Line " FNR ": " $0
      exit
    }
  }' "$EXPECTED/stock.csv" "$file")
[ -z "$problem" ] || fail "$problem"
pass "Every value stands under its heading. Ready to print."
