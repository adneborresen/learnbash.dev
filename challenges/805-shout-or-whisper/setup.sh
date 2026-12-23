# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir customs
echo "Value in kroner. Attach the invoice twice." > customs/no.txt
echo "Value in francs. Write the weight of every item." > customs/ch.txt
echo "Value in pounds. Add the phone number of the customer." > customs/gb.txt
cat > customs.sh <<'EOF'
#!/bin/bash
# Prints the customs note for a country: customs.sh CODE
if [ ! -f ~/customs/"$1.txt" ]; then
  echo "No note for $1" >&2
  exit 1
fi
echo "Customs note for $1"
cat ~/customs/"$1.txt"
EOF
chmod 755 customs.sh
keep customs/no.txt customs/ch.txt customs/gb.txt
fix_owner
