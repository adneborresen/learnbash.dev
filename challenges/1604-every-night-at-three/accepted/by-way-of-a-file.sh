crontab -l > ~/jobs.txt
echo "00 03 * * * ~/backup.sh >> ~/backup.log 2>&1" >> ~/jobs.txt
crontab ~/jobs.txt
