crontab - <<'EOF'
PATH=$PATH:/usr/local/bin
30 2 * * *  cd /home/learner/shop && ./daily-sales.sh >> daily-sales.log 2>&1
EOF
