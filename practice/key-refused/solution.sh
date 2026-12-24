ssh web01 cat version.txt
ssh backup01 cat last.txt
ls -l ~/.ssh
chmod 600 ~/.ssh/shop_key
ssh backup01 cat last.txt
ssh web01 cat version.txt
cat ~/servers.txt
sed -i 's/User admin/User deploy/' ~/.ssh/config
ssh web01 cat version.txt
