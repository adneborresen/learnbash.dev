crontab - <<'EOF'
SHELL=/bin/bash
PATH=/usr/local/bin:/usr/bin:/bin
0 6 * * * cd ~/shelf && ./make-list.sh &>> job.log
EOF
