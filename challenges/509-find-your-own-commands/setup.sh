# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir bin
cat > bin/day-report <<'EOF'
#!/bin/bash
# Writes today's figures to ~/day-report.txt.
{
  echo "DAY REPORT"
  echo "Orders: $(count-orders)"
  echo "Best seller: $(best-seller)"
  echo "Programs from: $PATH"
} > ~/day-report.txt
echo "Written: ~/day-report.txt"
EOF
cat > bin/count-orders <<'EOF'
#!/bin/bash
# Prints the number of orders.
wc -l < ~/orders.txt
EOF
cat > bin/best-seller <<'EOF'
#!/bin/bash
# Prints the article that was ordered most often.
sort ~/orders.txt | uniq -c | sort -nr | head -n 1
EOF
chmod 755 bin/day-report bin/count-orders bin/best-seller
awk 'BEGIN {
  split("teapot;blue mug;tea towel;blue mug;milk jug;teapot;blue mug;sugar bowl", item, ";")
  for (i = 0; i < 43; i++) print item[i * 3 % 8 + 1]
}' > orders.txt
# One cp instead of `keep`: every process is slow to start in the emulator.
mkdir -p "$EXPECTED"
cp --parents orders.txt bin/day-report bin/count-orders bin/best-seller "$EXPECTED/"
fix_owner
