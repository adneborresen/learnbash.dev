# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# time method status seconds page. The slowest: 31.207, 12.48, 10.05, 9.871, 9.6, then 9.58 and 8.914.
# As text, 9.871 would come first. Requests the visitor cancelled have "-" instead of a time.
awk 'BEGIN {
  srand(19)
  pages = split("/ /products/kettle /products/blue-mug /products/tea-towel /cart /checkout /login /search?q=lamp /search?q=wool /contact", page, " ")
  slow[77] = "200 9.871 /search?q=a"
  slow[148] = "200 12.48 /reports/2026"
  slow[149] = "500 9.58 /reports/2025"
  slow[263] = "504 31.207 /checkout"
  slow[390] = "200 8.914 /search?q=e"
  slow[402] = "200 10.05 /products?sort=price&page=9"
  slow[511] = "200 9.6 /images/warehouse.png"
  time = 8 * 3600
  for (n = 1; n <= 600; n++) {
    time += 1 + int(rand() * 60)
    printf "%02d:%02d:%02d ", int(time / 3600), int(time / 60) % 60, time % 60
    if (n in slow) print "GET", slow[n]
    else if (n % 97 == 0) print "GET 499 -", page[1 + int(rand() * pages)]
    else {
      seconds = rand() < 0.9 ? 0.02 + rand() * 0.6 : 1 + rand() * 6
      printf "%s %d %.3f %s\n", rand() < 0.9 ? "GET" : "POST", rand() < 0.95 ? 200 : 404, seconds, page[1 + int(rand() * pages)]
    }
  }
}' > requests.log
keep requests.log
sort -k 4,4nr requests.log | head -n 5 > "$EXPECTED/slowest.txt"
fix_owner
