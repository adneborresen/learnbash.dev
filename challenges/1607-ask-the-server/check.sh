# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/oil-prices.csv
if [ ! -e "$file" ]; then
  [ ! -f "$LEARNER_HOME/prices.csv" ] || fail "There is a ~/prices.csv now, but the list should be called ~/oil-prices.csv."
  fail "There is no ~/oil-prices.csv yet."
fi
[ -f "$file" ] || fail "~/oil-prices.csv should be a file."
[ -s "$file" ] || fail "~/oil-prices.csv is empty. Was there an error message in the terminal?"
same_text "$file" "$EXPECTED/lists/2027/prices.csv" && pass "This year's price list, straight from Crete. Samira can leave the mouse alone on Mondays."
grep -q '404 Not Found' "$file" && fail "~/oil-prices.csv isn't a price list. The server had nothing at the address you asked for, and its answer \"404 Not Found\" is in the file now."
same_text "$file" "$EXPECTED/lists/2026/prices.csv" && fail "~/oil-prices.csv is the price list of 2026. It is no longer valid."
grep -q '<h1>' "$file" && fail "~/oil-prices.csv contains a web page. The list itself has an address of its own: the page has a link to it."
grep -q '^  % Total' "$file" && fail "The progress table of curl is in ~/oil-prices.csv, too. Only the answer of the server belongs there."
fail "~/oil-prices.csv isn't exactly what the server sends for the price list of 2027. The first line is: $(head -n 1 "$file" | cut -c 1-80)"
