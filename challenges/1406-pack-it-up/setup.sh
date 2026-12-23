# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p catalogue/{pages,pictures/{lamps,mugs},texts}
# 24 pages and 9 drawings, about 350 KB of text that compresses well.
awk 'BEGIN {
  srand(1406)
  n = split("lamp mug teapot blanket candle vase tray scarf basket cushion", thing, " ")
  c = split("blue green grey red white yellow", colour, " ")
  for (block = 0; block < 6; block++)
    for (i = 1; i <= 45; i++)
      rows[block] = rows[block] sprintf("<tr><td>%d</td><td>%s</td><td>%s</td><td class=\"price\">%d.%d0</td></tr>\n", 4000 + block * 50 + i, thing[1 + int(rand() * n)], colour[1 + int(rand() * c)], 5 + rand() * 90, rand() * 10)
  for (p = 1; p <= 24; p++) {
    file = sprintf("catalogue/pages/page-%02d.html", p)
    printf "<h1>Winter catalogue, page %d</h1>\n%s%s", p, rows[p % 6], rows[int(p / 5)] > file
    close(file)
  }
  for (i = 1; i <= 380; i++) lines = lines sprintf("<line x1=\"%d\" y1=\"10\" x2=\"%d\" y2=\"%d\"/>\n", i, i * 2, 200 + i % 40)
  d = split("lamps/desk lamps/floor lamps/paper lamps/reading mugs/large mugs/small mugs/striped logo cover", drawing, " ")
  while (d) {
    file = "catalogue/pictures/" drawing[d--] ".svg"
    printf "<svg>\n<title>%s</title>\n%s</svg>\n", drawing[d + 1], lines > file
    close(file)
  }
}'
printf 'Dear customers,\n\nit is getting dark early. We have the lamps.\n' > "catalogue/texts/page one.txt"
printf 'Prices include tax.\n' > catalogue/texts/small-print.txt
printf 'Print on both sides, 1200 copies.\n' > catalogue/README.txt
printf 'paper = 135 g\nfold = middle\ncolours = 4\n' > catalogue/.print-settings
keep catalogue
fix_owner
