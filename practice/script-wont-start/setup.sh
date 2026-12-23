# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# product,number left. 9 and 10, 3 and 30: text comparison would show.
cat > stock.csv <<'EOF'
Kettle,24
Blue mug,4
Teapot,9
Tray,10
Tea towel,130
Candle,0
Set of 6 bowls,3
Vase,2
Lamp,30
Doormat,99
EOF
cat > low-stock.sh <<'EOF'
#!/bin/bash
# Lists the products that are running out.
# Usage: ./low-stock.sh [LIMIT]
# Without a limit: everything with fewer than 10 left.

limit=${1:-10}
while IFS=, read -r product count; do
  if [ "$count" -lt "$limit" ]; then
    echo "$product: $count left"
  fi
done < ~/stock.csv
EOF
mkdir -p "$EXPECTED"
for limit in 3 10 100; do HOME=$LEARNER_HOME bash low-stock.sh "$limit" > "$EXPECTED/$limit.txt"; done
# What her editor made of it: Windows line endings, and no x any more.
sed -i 's/$/\r/' low-stock.sh
chmod 644 low-stock.sh
keep stock.csv
fix_owner
