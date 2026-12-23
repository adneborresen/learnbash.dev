echo "UTC: Thursday 2027-03-04 21:30" > ~/times.txt
echo "Tokyo: $(TZ=Asia/Tokyo date -d "2027-03-04 21:30 UTC")" >> ~/times.txt
echo "New York: $(TZ=America/New_York date -d "2027-03-04 21:30 UTC")" >> ~/times.txt
