# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
echo 2618 > north.txt
echo 1902 > south.txt
: > switched-off.txt
cat > count-stock.sh <<'EOF'
#!/bin/bash
# Counts the goods in one warehouse and writes the number of pieces into a file.
# Usage: count-stock.sh north    (writes ~/north.txt)
#        count-stock.sh south    (writes ~/south.txt)
# Exit status: 0 if it worked, 1 if the scanners don't answer.
warehouse=$1
if [ "$warehouse" = north ]; then
  sleep 3
  pieces=2450
else
  sleep 2
  pieces=1760
fi
if grep -q "$warehouse" ~/switched-off.txt; then
  exit 1
fi
echo "$pieces" > ~/"$warehouse.txt"
EOF
cat > stocktake.sh <<'EOF'
#!/bin/bash
# Counts both warehouses at the same time and adds up the results.
~/count-stock.sh north &
~/count-stock.sh south &

total=$(( $(cat ~/north.txt) + $(cat ~/south.txt) ))
echo "Total: $total pieces"
EOF
chmod 755 count-stock.sh stocktake.sh
keep count-stock.sh
fix_owner
