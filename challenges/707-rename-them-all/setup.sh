# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p sales "$EXPECTED/sales"
printf 'How to read these files:\nreceipts = number of customers, total = EUR\n' > sales/read-me.md
printf 'txt is for text, csv is for tables\n' > sales/about-txt
printf 'month;receipts;total\n2022-12;1204;30411.90\n' > "sales/till 2022-12.txt.old"
cp sales/* "$EXPECTED/sales"
# 36 files, and how they should look at the end in $EXPECTED/sales.
awk -v expected="$EXPECTED/sales/" 'BEGIN {
  srand(7)
  for (y = 2023; y <= 2025; y++) for (m = 1; m <= 12; m++) {
    name = sprintf("till %d-%02d", y, m) (y == 2025 && m == 6 ? ".txt.new" : "")
    text = sprintf("month;receipts;total\n%d-%02d;%d;%d.%02d", y, m, 900 + rand() * 700, 21000 + rand() * 15000, rand() * 100)
    print text > ("sales/" name ".txt")
    print text > (expected name ".csv")
    close("sales/" name ".txt")
    close(expected name ".csv")
  }
}'
fix_owner
