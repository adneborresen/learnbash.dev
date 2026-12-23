# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p logs "$EXPECTED"
# Five months and the current log, 250 lines each. Seven lines are about order 7016.
awk 'BEGIN {
  srand(1408)
  split("shop-2026-07 shop-2026-08 shop-2026-09 shop-2026-10 shop-2026-11 shop", log_, " ")
  split("07 08 09 10 11 12", month, " ")
  n = split("placed,paid,packed,sent,delivered,page viewed,address changed,invoice printed", what, ",")
  event["2 221"] = "placed"; event["2 232"] = "paid"
  event["3 9"] = "sent, one lamp missing"; event["3 101"] = "complaint: one lamp missing"
  event["5 140"] = "second lamp sent"
  event["6 52"] = "sent back by the customer"; event["6 83"] = "parcel arrived in the warehouse"
  for (m = 1; m <= 6; m++) {
    file = "logs/" log_[m] ".log"
    for (i = 0; i < 250; i++) {
      order = 6000 + m * 400 + int(rand() * 390)
      if (order == 7016) order++
      text = "order " order " " what[1 + int(rand() * n)]
      if ((m " " i) in event) text = "order 7016 " event[m " " i]
      line = sprintf("2026-%s-%02d %02d:%02d %s", month[m], 1 + int(i / 10), 8 + i % 10, i * 7 % 60, text)
      print line > file
      if (m < 6) print line > "/run/learnbash/expected/old"
      if ((m " " i) in event) print line > "/run/learnbash/expected/order"
    }
    close(file)
  }
}'
gzip -n logs/shop-2026-0[78].log
keep logs/shop.log
fix_owner
