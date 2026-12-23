# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 200: 412, 304: 87, 404: 41, 301: 16, 500: 9, 403: 5, 503: 2. As text, 9 would come before 87. Some
# pages and sizes look like status codes too.
awk 'BEGIN {
  srand(25)
  split("200 304 404 301 500 403 503", code, " ")
  split("412 87 41 16 9 5 2", left, " ")
  pages = split("/ /products/kettle /products/200 /products/404 /products/500 /cart /checkout /images/logo.png /style.css /offers/301", page, " ")
  split("200 404 500 1432 5120 8721 304 12044", size, " ")
  total = 572
  time = 6 * 3600
  for (n = total; n > 0; n--) {
    time += 1 + int(rand() * 60)
    pick = int(rand() * n)
    for (i = 1; pick >= left[i]; i++) pick -= left[i]
    left[i]--
    printf "203.0.113.%d - - [14/Dec/2026:%02d:%02d:%02d +0100] \"GET %s HTTP/1.1\" %d %d\n", 1 + int(rand() * 90), int(time / 3600), int(time / 60) % 60, time % 60, page[1 + int(rand() * pages)], code[i], size[1 + int(rand() * 8)]
  }
}' > access.log
keep access.log
awk '{ print $9 }' access.log | sort | uniq -c | sort -nr | awk '{ print $1, $2 }' > "$EXPECTED/status.txt"
fix_owner
