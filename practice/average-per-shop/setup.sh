# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# Six shops, open on a different number of days, mixed up. "York" is part of "New York", and the
# average of Oslo ends in a zero (310.50). Four averages have to be rounded up. None lies exactly
# between two cents, so every way of adding and rounding gives the same.
awk 'BEGIN {
  srand(12)
  shops = split("Oslo,New York,Bergen,York,Den Haag,Lisbon", shop, ",")
  split("0,410,560,95,700,240", base, ",")
  split("310.40,299.10,322.00", oslo, ",")
  print "date;shop;sales"
  for (day = 1; day <= 30; day++)
    for (i = 1; i <= shops; i++) {
      if (i == 1) { if (day % 10 == 4) amount = oslo[++o]; else continue }
      else if ((day + i) % (i + 1) == 0) continue
      else amount = sprintf("%.2f", base[i] + rand() * 300)
      printf "2026-11-%02d;%s;%s\n", day, shop[i], amount
    }
}' > sales.csv
keep sales.csv
awk -F ';' 'NR > 1 { sum[$2] += $3; count[$2]++ }
  END { for (shop in sum) printf "%s;%.2f\n", shop, sum[shop] / count[shop] }' sales.csv |
  sort > "$EXPECTED/averages.txt"
fix_owner
