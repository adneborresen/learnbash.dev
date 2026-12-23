crontab -l
cat ~/shop/daily-sales.log
type sum-sales
cat > ~/shop/daily-sales.sh <<'EOF'
#!/bin/bash
# Writes the sales of the day before to reports/YYYY-MM-DD.txt.
# Runs every night at half past two (see crontab -l).

PATH=$PATH:/usr/local/bin
cd ~/shop || exit 1

day=$(date -d yesterday +%F)
sales=$(sum-sales "data/$day.csv")
printf 'Sales of %s\n%s\n' "$day" "$sales" > "reports/$day.txt"
EOF
env -i HOME="$HOME" PATH=/usr/bin:/bin /bin/sh -c ~/shop/daily-sales.sh
ls ~/shop/reports
