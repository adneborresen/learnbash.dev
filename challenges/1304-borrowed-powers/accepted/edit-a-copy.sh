# shellcheck disable=SC2024 # that is the point
sudo cat /etc/alarm/closed-days > ~/closed-days
echo "2027-01-02" >> ~/closed-days
sudo cp ~/closed-days /etc/alarm/closed-days
