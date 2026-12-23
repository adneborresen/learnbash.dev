# shellcheck disable=SC2154
echo "Version $version: $(grep open ~/orders.txt | wc -l) of $(wc -l < ~/orders.txt) orders open" > ~/status.txt
