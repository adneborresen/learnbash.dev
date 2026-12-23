sed -i '3i cd ~/shelf' ~/shelf/make-list.sh
echo "0 6 * * * /home/learner/shelf/make-list.sh >> /home/learner/shelf/job.log 2>&1" | crontab -
