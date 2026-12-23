# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# The coffee list for the working days of November 2026: 92 lines, 8 people, 1 to 3 cups per
# line. Jo is also the beginning of Johan.
awk 'BEGIN {
  n = split("Farah Jo Stijn Amara Nkechi Johan Mei Luca", who, " ")
  split("Mon Tue Wed Thu Fri", day, " ")
  for (d = 2; d <= 27; d++) {
    w = (d - 2) % 7 + 1
    if (w > 5) continue
    for (i = 0; i < n; i++) {
      p = (i * 3 + d) % n + 1
      if ((d * 3 + p * 5) % 7 < 3 + p % 3) printf "%s %02d  %-8s %d\n", day[w], d, who[p], 1 + (d + p * i) % 3
    }
  }
}' > coffee.txt
keep coffee.txt
awk '{ cups[$3] += $4 } END { for (name in cups) print name, cups[name] }' coffee.txt | sort > "$EXPECTED/cups.txt"
fix_owner
