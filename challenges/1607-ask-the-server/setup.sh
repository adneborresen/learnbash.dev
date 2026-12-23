# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
host_names oil.test
# No answer from the DNS here. Without this, a misspelt name takes ten seconds.
echo 'options timeout:1 attempts:1' > /etc/resolv.conf
mkdir -p /srv/oil/lists/2026 /srv/oil/lists/2027 "$EXPECTED"
cat > /srv/oil/index.html <<'EOF'
<!doctype html>
<html lang="en">
<head>
  <title>Olive oil from Crete</title>
</head>
<body>
  <h1>Olive oil from Crete</h1>
  <p>41 families, 12 000 trees, one mill. Since 1931.</p>
  <h2>For our partners</h2>
  <ul>
    <li><a href="lists/2027/prices.csv">Price list 2027</a>, valid from 1 January</li>
    <li><a href="lists/2026/prices.csv">Price list 2026</a>, no longer valid</li>
    <li><a href="harvest.html">How the harvest was</a></li>
  </ul>
  <p>We have moved some files. If an address from an old mail doesn't work, start here.</p>
</body>
</html>
EOF
echo '<h1>The harvest</h1><p>Little rain, very good oil.</p>' > /srv/oil/harvest.html
awk 'BEGIN {
  n = split("Koroneiki|Tsounati|Throuba|Early harvest|From the old trees", oil, "|")
  m = split("0.25 0.50 0.75 5.00", size, " ")
  for (year = 2026; year <= 2027; year++) {
    file = "/srv/oil/lists/" year "/prices.csv"
    print "article;oil;litres;price" > file
    for (i = 1; i <= n; i++)
      for (j = 1; j <= m; j++)
        printf "%d;%s;%s;%.2f\n", 100 * i + j, oil[i], size[j], (3.2 + i * 0.9) * (size[j] + 0.2) * (year == 2027 ? 1.08 : 1) > file
  }
}'
cp -r /srv/oil/. "$EXPECTED/"
start_web_server /srv/oil 80
fix_owner
