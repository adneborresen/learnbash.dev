TZ=Asia/Tokyo date --date="4 March 2027 21:30 UTC"
TZ=America/New_York date --date="4 March 2027 21:30 UTC"
printf 'UTC: Thursday 2027-03-04 21:30\nTokyo: Friday 2027-03-05 06:30\nNew York: Thursday 2027-03-04 16:30' > ~/times.txt
