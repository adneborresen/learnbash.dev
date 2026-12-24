sed -i '3i cd ~/shelf || exit 1' ~/shelf/make-list.sh
sed -i 's|^to-euro|/usr/local/bin/to-euro|' ~/shelf/make-list.sh
echo "0 6 * * * /home/learner/shelf/make-list.sh 2>&1 >> /home/learner/shelf/job.log" | crontab -
