# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > import-stock <<'EOF'
#!/bin/bash
# Reads the delivery and books it into the stock list. This takes a while.
echo "started: 40 mugs" >> ~/stock.log
sleep 3
echo "finished" >> ~/stock.log
EOF
cat > update-stock.sh <<'EOF'
#!/bin/bash
# Runs when somebody presses "Update stock" on the warehouse screen.
~/import-stock
EOF
cat > press-twice.sh <<'EOF'
#!/bin/bash
# Two people press "Update stock", the second one a moment later.
echo "--- pressed twice" >> ~/stock.log
~/update-stock.sh &        # & starts a command and doesn't wait for it
sleep 1
~/update-stock.sh
echo "The second one ended with status $?."
wait                       # now wait for the first one, too
cat ~/stock.log
EOF
chmod 755 import-stock update-stock.sh press-twice.sh
keep import-stock
fix_owner
