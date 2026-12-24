# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# order;product;status. 180 orders, 13 of them LATE and 6 LOST. CHOCOLATE and
# PLATE contain LATE, and THE LOST CITY contains LOST.
awk 'BEGIN {
  split("WOOL SCARF|CHOCOLATE BOX|DESK LAMP|COTTON BAG|SERVING PLATE|TEA TOWEL|WALL CLOCK|BOARD GAME THE LOST CITY|DOOR MAT|LUNCH BOX|PENCIL CASE|UMBRELLA", product, "|")
  for (i = 1; i <= 180; i++) status[i] = i <= 13 ? "LATE" : i <= 19 ? "LOST" : i <= 31 ? "RETURNED" : i <= 64 ? "ON ITS WAY" : "DELIVERED"
  srand(311)
  for (i = 180; i > 1; i--) { j = int(rand() * i) + 1; t = status[i]; status[i] = status[j]; status[j] = t }
  for (i = 1; i <= 180; i++) printf "%d;%s;%s\n", 41500 + i, product[int(rand() * 12) + 1], status[i]
}' > deliveries.txt
fix_owner
