# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# Three days of the shop's log, in a shuffled, but fixed order for each day.
# On the 15th the card service has a bad day, and the ranking is another one.
awk '
function random(n) { x = (x * 1103 + 12345) % 65536; return int(x / 7) % n }
function add(times, level, part, text,   i) {
  for (i = 0; i < times; i++) { n++; what[n] = level " " part " " text }
}
function write(day,   i, j, t, second) {
  for (i = n; i > 1; i--) { j = 1 + random(i); t = what[i]; what[i] = what[j]; what[j] = t }
  for (i = 1; i <= n; i++) {
    second = 7 * 3600 + i * int(50000 / n) + random(200)
    printf "%s %02d:%02d:%02d %s\n", day, int(second / 3600), int(second / 60) % 60, second % 60, what[i]
  }
  n = 0
}
function usual() {
  add(34, "INFO", "search", "Found 12 products"); add(21, "INFO", "cart", "Product added")
  add(18, "INFO", "payment", "Card accepted"); add(17, "INFO", "mail", "Order confirmed")
  add(14, "INFO", "login", "Welcome back"); add(8, "WARN", "login", "Wrong password")
  add(6, "WARN", "photos", "Picture is larger than 5 MB")
}
BEGIN {
  x = 1703
  usual()
  add(11, "ERROR", "search", "The index is not ready"); add(2, "ERROR", "payment", "The bank does not answer")
  add(3, "ERROR", "cart", "Out of stock"); add(5, "ERROR", "mail", "Mailbox full"); add(2, "ERROR", "photos", "Can not read the picture")
  add(3, "INFO", "search", "Nothing found for ERROR 404"); add(2, "WARN", "mail", "Parcel is late, now expected on 2026-12-15")
  write("2026-12-14")
  usual()
  add(3, "ERROR", "search", "The index is not ready"); add(11, "ERROR", "payment", "The bank does not answer")
  add(4, "ERROR", "cart", "Out of stock"); add(1, "ERROR", "mail", "Mailbox full")
  add(4, "WARN", "payment", "Last ERROR 9 seconds ago")
  write("2026-12-15")
  usual()
  add(9, "ERROR", "search", "The index is not ready"); add(1, "ERROR", "payment", "The bank does not answer")
  add(2, "ERROR", "cart", "Out of stock"); add(3, "ERROR", "mail", "Mailbox full"); add(2, "ERROR", "photos", "Can not read the picture")
  add(2, "INFO", "mail", "Answer to a message of 2026-12-15")
  write("2026-12-16")
}' > shop.log
fix_owner
