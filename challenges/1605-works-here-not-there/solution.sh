cat ~/shelf/make-list.sh
type to-euro
cat > ~/shelf/make-list.sh <<'EOF'
#!/bin/bash
# Makes the list for the shelf labels: every product with its price in euros.
cd /home/learner/shelf || exit 1
/usr/local/bin/to-euro prices.csv > list.txt
echo "$(wc -l < list.txt) products in the list"
EOF
echo "0 6 * * * /home/learner/shelf/make-list.sh >> /home/learner/shelf/job.log 2>&1" | crontab -
env -i HOME="$HOME" PATH=/usr/bin:/bin ~/shelf/make-list.sh
