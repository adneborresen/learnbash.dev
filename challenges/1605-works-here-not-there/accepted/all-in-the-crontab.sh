crontab - <<'EOF'
PATH=/usr/local/bin:/usr/bin:/bin
0 6 * * * cd /home/learner/shelf && ./make-list.sh >> job.log 2>&1
EOF
