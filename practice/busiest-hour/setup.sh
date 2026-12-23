# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# The requests of one day. Hour 09 has the most: 96, of which 30 from IPv6 addresses, whose colons
# confuse a plain "cut -d :". Without them, hour 14 would win with 80.
awk 'BEGIN {
  srand(14)
  split("8 5 3 2 3 6 14 25 41 66 38 41 47 44 80 40 38 42 39 36 33 29 20 14", old, " ")
  pages = split("/ /products/kettle /products/blue-mug /products/tea-towel /cart /checkout /images/logo.png /style.css /search?q=lamp /contact", page, " ")
  for (hour = 0; hour < 24; hour++) {
    new = hour == 9 ? 30 : hour == 14 ? 5 : hour > 6 ? 2 : 0
    total = old[hour + 1] + new
    for (i = 0; i < total; i++) {
      second = int(i * 3600 / total + rand() * 3600 / total)
      ip = rand() * (total - i) < new ? sprintf("2001:db8:%x::%x", 16 + int(rand() * 9), 1 + int(rand() * 40)) : ""
      if (ip) new--
      else ip = "203.0.113." 1 + int(rand() * 90)
      status = rand() < 0.93 ? 200 : 404
      printf "%s - - [14/Dec/2026:%02d:%02d:%02d +0100] \"GET %s HTTP/1.1\" %d %d\n", ip, hour, second / 60, second % 60, page[1 + int(rand() * pages)], status, 200 + int(rand() * 9000)
    }
  }
}' > access.log
fix_owner
