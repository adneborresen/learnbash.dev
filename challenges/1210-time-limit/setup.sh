# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > ask-supplier.sh <<'EOF'
#!/bin/bash
# Asks one supplier how long a delivery takes at the moment, and prints the answer.
# Usage: ask-supplier.sh NAME
# Exit status: 0 if there is an answer, another one if the question can't be asked.
case $1 in
  lund) sleep 1; echo "lund: 2 days" ;;
  rossi) sleep 100000 ;;       # accepts the question and never answers
  okafor) sleep 1; echo "okafor: 5 days" ;;
  *) exit 7 ;;                 # there is no such server any more
esac
EOF
cat > delivery-times.sh <<'EOF'
#!/bin/bash
# Prints how long each supplier needs for a delivery at the moment.
for supplier in lund rossi tanaka okafor; do
  ~/ask-supplier.sh "$supplier"
done
EOF
chmod 755 ask-supplier.sh delivery-times.sh
keep ask-supplier.sh
fix_owner
