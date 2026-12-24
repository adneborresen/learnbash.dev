# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > box-labels.sh <<'EOF'
#!/bin/bash
# ./box-labels.sh ORDER BOXES
for box in {1..$2}; do
  echo "Order $1, box $box of $2"
done
EOF
chmod 755 box-labels.sh
fix_owner
