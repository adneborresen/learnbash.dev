crontab -l > ~/jobs.txt
echo "0 3 * * * /home/learner/backup.sh" >> ~/jobs.txt
