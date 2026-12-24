date -d "2027-03-04 21:30" "+UTC: %A %F %H:%M" > ~/times.txt
TZ=Asia/Tokyo date -d "2027-03-04 21:30" "+Tokyo: %A %F %H:%M" >> ~/times.txt
TZ=America/New_York date -d "2027-03-04 21:30" "+New York: %A %F %H:%M" >> ~/times.txt
