# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p shop backups bin .cache   # crontab keeps a copy of the old list in ~/.cache
printf '7301;teapot;open\n7302;tray;sent\n7303;mug;open\n' > shop/orders.txt
cat > backup.sh <<'EOF'
#!/bin/bash
# Packs the orders into ~/backups/orders-YYYY-MM-DD.tar.gz.
cd /home/learner || exit 1
file=backups/orders-$(date +%F).tar.gz
tar -czf "$file" shop && echo "Saved in ~/$file"
EOF
cat > bin/open-orders.sh <<'EOF'
#!/bin/bash
# The orders that still have to be packed, for the printer in the warehouse.
grep 'open$' /home/learner/shop/orders.txt > /home/learner/shop/to-pack.txt
EOF
chmod 755 backup.sh bin/open-orders.sh
keep backup.sh
fix_owner
crontab -u learner - <<'EOF'
# minute hour day month weekday  command
15 7 * * 1-5  /home/learner/bin/open-orders.sh
EOF
start_cron
