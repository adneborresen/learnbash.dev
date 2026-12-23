# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir orders
# The shop was closed in August: that file has only the header.
awk 'BEGIN {
  srand(7)
  people = split("Priya Raman,Tomasz Nowak,Ada Lovelace,Bao Tran,Mireille Petit,Wanjiru Kamau,Oda Lindgren,Sam Berg,Nikos Pappas,Teodora Ilieva", name, ",")
  split("41 33 38 29 36 44 27 0 39 47 85 96", orders, " ")
  number = 20000
  for (month = 1; month <= 12; month++) {
    file = sprintf("orders/2026-%02d.csv", month)
    print "order;date;customer;total" > file
    for (i = 0; i < orders[month]; i++)
      printf "%d;2026-%02d-%02d;%s;%.2f\n", ++number, month, 1 + int(i * 28 / orders[month]), name[1 + int(rand() * people)], 5 + rand() * 180 > file
    close(file)
  }
}'
head -n 61 orders/2026-11.csv > orders/2026-11.csv.old
printf 'The totals are in euros.\nClosed for the holidays in August.\n' > orders/notes.txt
fix_owner
