cat ~/mail.txt
date -d "2027-03-04 21:30 UTC" "+UTC: %A %F %H:%M" > ~/times.txt
TZ=Asia/Tokyo date -d "2027-03-04 21:30 UTC" "+Tokyo: %A %F %H:%M" >> ~/times.txt
TZ=America/New_York date -d "2027-03-04 21:30 UTC" "+New York: %A %F %H:%M" >> ~/times.txt
cat ~/times.txt
