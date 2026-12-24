# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > orders.csv <<'EOF'
order,customer,article,unit price,pieces,price,note
4711,Priya Nair,mug,8.50,1,8.50,
4712,Tomasz Zielinski,teapot,24.00,1,24.00,gift
4713,Ada Lovelace,tray,7.00,2,14.00,call first
4714,Jonas Berg,kettle,39.00,1,39.00,
4715,Mei Tanaka,mug,8.50,6,51.00,gift
EOF
# With Windows line endings, as Excel writes them.
printf '%s\r\n' 'month,2025,2026,returns' 'January,18230,21904,41' 'February,16011,19875,38' 'March,17450,,' 'April,16720,20118,29' > visits.csv
cat > csvcol <<'EOF'
#!/bin/bash
# Usage: ./csvcol COLUMN FILE
EOF
chmod 755 csvcol
fix_owner
