# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p shop/data shop/reports .cache /usr/local/bin "$EXPECTED"   # crontab keeps a copy in ~/.cache
# In a folder that a terminal looks into, but cron doesn't.
cat > /usr/local/bin/sum-sales <<'EOF'
#!/bin/bash
# Usage: sum-sales FILE
# Prints the number of sales in FILE and their total.
awk -F, '{ total += $3 } END { printf "%d sales, %.2f in total\n", NR, total }' "$1"
EOF
chmod 755 /usr/local/bin/sum-sales

# The sales of the last seven days, and of today: when midnight passes before the check,
# today is yesterday. For the first three, somebody still started the script by hand.
for n in 7 6 5 4 3 2 1 0; do printf '%(%F)T\n' $((EPOCHSECONDS - n * 86400)); done |
  awk -v right="$EXPECTED/" '
    function report(file) { printf "Sales of %s\n%d sales, %.2f in total\n", $1, sales, total > file }
    BEGIN {
      srand(30)
      split("mug lamp vase blanket teapot tray candle", product, " ")
      script = "/home/learner/shop/daily-sales.sh: line "
    }
    {
      sales = 12 + int(rand() * 20)
      total = 0
      for (i = 1; i <= sales; i++) {
        price = 4 + int(rand() * 9000) / 100
        total += price
        printf "%d,%s,%.2f\n", NR * 100 + i, product[1 + int(rand() * 7)], price > ("shop/data/" $1 ".csv")
      }
      if (NR <= 3) report("shop/reports/" $1 ".txt")
      else if (NR <= 7) printf "%s6: sum-sales: command not found\n%s7: reports/%s.txt: No such file or directory\n", script, script, $1 > "shop/daily-sales.log"
      if (NR >= 7) report(right $1 ".txt")
    }'

cat > shop/daily-sales.sh <<'EOF'
#!/bin/bash
# Writes the sales of the day before to reports/YYYY-MM-DD.txt.
# Runs every night at half past two (see crontab -l).

day=$(date -d yesterday +%F)
sales=$(sum-sales "data/$day.csv")
printf 'Sales of %s\n%s\n' "$day" "$sales" > "reports/$day.txt"
EOF
chmod 755 shop/daily-sales.sh
fix_owner
crontab -u learner - <<'EOF'
# minute hour day month weekday  command
30 2 * * *  /home/learner/shop/daily-sales.sh >> /home/learner/shop/daily-sales.log 2>&1
EOF
start_cron
