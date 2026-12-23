# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > print-labels.sh <<'EOF'
#!/bin/bash
# Prints the address labels for today's parcels.
echo -n > ~/labels.log        # empty until a printer is chosen
until [[ $printer == [12] ]]; do
  read -r -p "Which printer? Type 1 for the office, 2 for the warehouse: " printer || exit 1
done
names=(- office warehouse)
echo "Printing 800 labels, printer: ${names[$printer]}" > ~/labels.log
echo "Printing in the ${names[$printer]}. This takes 40 minutes."
for ((number = 1; number <= 800; number++)); do
  sleep 3        # a label needs three seconds
  echo "label $number" >> ~/labels.log
done
echo "All labels are printed."
EOF
chmod 755 print-labels.sh
keep print-labels.sh
fix_owner
