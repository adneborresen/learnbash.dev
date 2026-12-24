chmod 600 ~/.ssh/*
sed -i 's/User .*/User deploy/' ~/.ssh/config
