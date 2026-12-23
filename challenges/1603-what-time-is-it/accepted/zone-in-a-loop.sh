for zone in UTC Asia/Tokyo America/New_York; do name=${zone##*/}; echo "${name//_/ }: $(TZ=$zone date -d "2027-03-04 21:30 UTC" "+%A %F %H:%M")"; done > ~/times.txt
