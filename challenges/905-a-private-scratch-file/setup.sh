# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir slips
cat > orders.txt <<'EOF'
1041 teapot
1042 candle
1041 mug
1042 blanket
1043 desk lamp
1041 kettle
1042 bowl
EOF
cat > slip.sh <<'EOF'
#!/bin/bash
# Prints the packing slip of one order: ./slip.sh 1041
order=$1
grep "^$order " ~/orders.txt | cut -d " " -f 2- | sort > /tmp/slip.txt
~/print-slip "$order" /tmp/slip.txt
rm /tmp/slip.txt
EOF
cat > print-slip <<'EOF'
#!/bin/bash
# Prints a file with the number of the order above it: ./print-slip 1041 FILE
sleep 2     # the printer needs a moment to warm up
{
  echo "Order $1"
  cat "$2"
} > ~/slips/"$1".txt
EOF
cat > both-tables.sh <<'EOF'
#!/bin/bash
# Two packing tables print a slip at the same moment.
~/slip.sh 1041 &      # & starts a command and doesn't wait for it
~/slip.sh 1042 &
wait                  # now wait until both have finished
cat ~/slips/1041.txt ~/slips/1042.txt
EOF
chmod 755 slip.sh print-slip both-tables.sh
keep orders.txt print-slip
fix_owner
