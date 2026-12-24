# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p /var/lib/label-printer
echo 31 > /var/lib/label-printer/state
cat > print-labels <<'EOF'
#!/bin/bash
# Label printer, packing table 2
echo "Sending 12 labels to the printer."
echo "Finished."
exit "$(cat /var/lib/label-printer/state)"
EOF
chmod 755 print-labels
cat > status-codes.txt <<'EOF'
print-labels ends with one of these numbers:

  0   all labels printed
 12   no labels left on the roll
 21   the printer is switched off
 31   the lid of the printer is open
 40   the queue is damaged
EOF
fix_owner
