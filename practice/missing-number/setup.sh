# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# number;date;customer;amount, by customer. The numbers go from 987 to 1043. 1014 is missing and 1031
# is there twice, so there are 57 lines for 57 numbers. One amount is 1014.00.
awk 'BEGIN {
  srand(21)
  people = split("Ada Lovelace,Amara Okafor,Anna Meyer,Bao Tran,Harbour Paper,Mireille Petit,Oda Lindgren,Priya Raman,Sam Berg,Tomasz Nowak,Wanjiru Kamau", name, ",")
  for (n = 987; n <= 1043; n++) {
    if (n == 1014) continue
    customer = 1 + int(rand() * people)
    line = sprintf("%d;2026-12-%02d;%s;%.2f", n, 1 + int((n - 987) / 3), name[customer], n == 1002 ? 1014 : 15 + rand() * 400)
    list[customer] = list[customer] line "\n"
    if (n == 1031) twice = customer SUBSEP line
  }
  split(twice, part, SUBSEP)
  list[part[1]] = list[part[1]] part[2] "\n"
  for (i = 1; i <= people; i++) printf "%s", list[i]
}' > invoices.txt
fix_owner
