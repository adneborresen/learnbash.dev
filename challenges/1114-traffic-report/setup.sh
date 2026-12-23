# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# One evening of a web server: 404 requests in a shuffled, but fixed order.
#   312 from people with status 200, for 11 pages, each with a different number of visits
#    46 from people with another status, some of them with 200 bytes
#    46 from bots, all with status 200; only bots read /robots.txt
# Two pages have "bot" in their names, one has "200". Many addresses have a ?query.
awk '
function random(n) { x = (x * 1103 + 12345) % 65536; return int(x / 7) % n }
function add(times, page, query, status, size, agent,   i) {
  for (i = 0; i < times; i++) {
    n++
    request[n] = page query
    result[n] = status " " (size == "-" ? size : size + (size > 1000 ? random(900) : 0))
    who[n] = agent ? bot[1 + i % 3] : person[1 + random(5)]
  }
}
BEGIN {
  x = 1114
  split("Mozilla/5.0 (iPhone; CPU iPhone OS 19_1 like Mac OS X) Safari/605.1|Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/143.0|" \
        "Mozilla/5.0 (X11; Linux x86_64) Firefox/146.0|Mozilla/5.0 (Linux; Android 16; Pixel 9) Chrome/143.0|" \
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) Safari/605.1", person, "|")
  split("Mozilla/5.0 (compatible; SearchBot/2.1; +https://search.example/about)|pricebot/1.4|Linkbot/3.0 (+https://link.example)", bot, "|")
  split("-|https://search.example/?q=tin+robot|https://tv.example/small-shops|https://shop.example/", from, "|")
  add(44, "/", "", 200, 8200);                       add(30, "/", "?from=tv", 200, 8200)
  add(36, "/products/tin-robot", "", 200, 21500);    add(25, "/products/tin-robot", "?from=tv", 200, 21500)
  add(35, "/products/enamel-mug", "", 200, 17300);   add(12, "/products/enamel-mug", "?size=large", 200, 17300)
  add(33, "/products/water-bottle", "", 200, 18900)
  add(27, "/products/desk-lamp", "", 200, 24100)
  add(22, "/products/200-candles", "", 200, 15600)
  add(11, "/products", "", 200, 12800);              add(8, "/products", "?page=2", 200, 12100)
  add(14, "/cart", "", 200, 6100)
  add(9, "/delivery", "", 200, 4400);                add(6, "/about", "", 200, 5200)
  add(8, "/", "", 304, "-");                         add(6, "/products/enamel-mug", "", 304, "-")
  add(7, "/", "?from=tv", 503, 200);                 add(5, "/cart", "", 500, 200)
  add(6, "/products/tea-pot", "", 404, 200);         add(9, "/wp-login.php", "", 404, 200)
  add(5, "/products/tin-robot", "?from=tv", 503, 200)
  add(12, "/", "", 200, 8200, 1);                    add(9, "/products", "", 200, 12800, 1)
  add(8, "/products/enamel-mug", "", 200, 17300, 1); add(7, "/products/desk-lamp", "", 200, 24100, 1)
  add(6, "/robots.txt", "", 200, 68, 1);             add(4, "/about", "", 200, 5200, 1)
  for (i = n; i > 1; i--) {
    j = 1 + random(i)
    t = request[i]; request[i] = request[j]; request[j] = t
    t = result[i]; result[i] = result[j]; result[j] = t
    t = who[i]; who[i] = who[j]; who[j] = t
  }
  for (i = 1; i <= n; i++) {
    second = 20 * 3600 + 30 * 60 + i * 11 + random(9)
    printf "%s - - [13/Dec/2026:%02d:%02d:%02d +0100] \"GET %s HTTP/1.1\" %s \"%s\" \"%s\"\n", \
      ("203.0.113." 1 + random(250)), int(second / 3600), int(second / 60) % 60, second % 60, request[i], result[i], from[1 + random(4)], who[i]
  }
}' > access.log
keep access.log
{
  printf '%-24s %6s %9s\n' Page Visits Bytes
  awk '$9 == 200 && !/[Bb]ot\// { sub(/\?.*/, "", $7); visits[$7]++; bytes[$7] += $10 }
    END { for (page in visits) printf "%-24s %6d %9d\n", page, visits[page], bytes[page] }' access.log | sort -k 2 -nr
} > "$EXPECTED/traffic.txt"
fix_owner
