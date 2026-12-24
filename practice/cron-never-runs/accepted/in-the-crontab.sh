crontab - <<'EOF'
PATH=/usr/local/bin:/usr/bin:/bin
# every night at half past two
30 2 * * *  cd /home/learner/shop && ./daily-sales.sh >> daily-sales.log 2>&1
EOF
