# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf '4.12.7\n' > version.txt
# 96 orders; 17 are open, most of them among the newest.
awk 'BEGIN {
  n = split("Amara Tomasz Priya Mateo Ingrid Kwame Leila Hiroshi Sofia Emeka", name, " ")
  for (i = 1; i <= 96; i++)
    print 20410 + i, name[(i * 7) % n + 1], (i % 11 == 6 || i > 78 && i % 2 ? "open" : "sent")
}' > orders.txt
keep version.txt orders.txt
fix_owner
