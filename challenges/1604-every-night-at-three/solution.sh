crontab -l
{ crontab -l; echo "0 3 * * * /home/learner/backup.sh"; } | crontab -
crontab -l
