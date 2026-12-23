# shellcheck disable=SC2016
echo 'Version $(cat ~/version.txt): $(grep open ~/orders.txt | wc -l) of $(wc -l < ~/orders.txt) orders open' > ~/status.txt
