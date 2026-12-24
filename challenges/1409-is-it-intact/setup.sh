# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir books
cd books || exit 1
awk 'BEGIN {
  srand(1409)
  n = split("rent,stamps,electricity,sales,sales,sales,paper bags,insurance,repairs,wages", what, ",")
  for (year = 2017; year <= 2025; year++) {
    file = "books-" year ".csv"
    print "date,what,amount" > file
    for (i = 0; i < 60; i++)
      printf "%d-%02d-%02d,%s,%d.%02d\n", year, 1 + int(i / 5), 1 + i % 5 * 6, what[1 + int(rand() * n)], 1000 + rand() * 1000, rand() * 100 > file
    close(file)
  }
}'
sha256sum books-*.csv > SHA256SUMS
printf 'SHA256SUMS was made on 12 January 2026, before the disk went into the cupboard.\n' > notes.txt
# One digit in one line of 2021 is another one now. The size stays the same, and so does the date.
awk 'NR == 38 { digit = substr($0, length($0) - 5, 1); $0 = substr($0, 1, length($0) - 6) (digit + 6) % 10 substr($0, length($0) - 4) } { print }' books-2021.csv > new
cat new > books-2021.csv
rm new
touch -d '2026-01-12 17:30' -- *
touch -d '2026-11-30 09:12' books-2023.csv
fix_owner
