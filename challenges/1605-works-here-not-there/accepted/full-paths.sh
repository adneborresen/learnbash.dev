cat > ~/shelf/make-list.sh <<'EOF'
#!/bin/bash
PATH=/usr/local/bin:$PATH
exec >> ~/shelf/job.log 2>&1
to-euro ~/shelf/prices.csv > ~/shelf/list.txt
echo "$(date) $(wc -l < ~/shelf/list.txt) products in the list"
EOF
