# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir messages refunds
echo "Hello, when will the blue mugs be back? Ama" > "messages/blue mugs.txt"
echo "The kettle leaks. I would like a refund, please. Jonas" > "messages/order 1041.txt"
echo "I sent the lamp back two weeks ago. Where is my refund? Mei" > "messages/-please-.txt"
echo "Refused to pay twice. One refund is missing. Tariq" > "messages/--- hello ---.txt"
echo "Is the 20 percent also for tea towels? Sofia" > "messages/-20 percent.txt"
cat > sort-messages.sh <<'EOF'
#!/bin/bash
# Moves every message about a refund to ~/refunds.
cd ~/messages || exit 1
for message in *; do
  if grep "refund" "$message" > /dev/null; then
    mv "$message" ~/refunds/
  fi
done
EOF
chmod 755 sort-messages.sh
fix_owner
