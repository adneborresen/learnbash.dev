# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 240 payments, a few of them refunds. The total has five digits before the point, so awk's plain
# print rounds it to one decimal.
awk 'BEGIN {
  srand(4)
  people = split("Priya Raman,Tomasz Nowak,Ada Lovelace,Bao Tran,Mireille Petit,Wanjiru Kamau,Oda Lindgren,Sam Berg,Nikos Pappas,Teodora Ilieva", name, ",")
  ways = split("card,card,card,transfer,voucher", way, ",")
  print "date,customer,method,amount"
  for (i = 0; i < 240; i++) {
    cents = 495 + int(rand() * 17000)
    if (i == 0) cents = 4250
    if (i % 24 == 17) cents = -cents
    printf "2026-11-%02d,%s,%s,%.2f\n", 1 + int(i / 8), name[1 + int(rand() * people)], way[1 + int(rand() * ways)], cents / 100
  }
}' > payments.csv
fix_owner
