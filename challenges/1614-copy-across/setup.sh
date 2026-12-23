# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir .ssh pictures
# A key pair made for this challenge. It is the same on every machine (setup has to be repeatable),
# and opens nothing but the account below.
cat > .ssh/id_ed25519 <<'EOF'
-----BEGIN OPENSSH PRIVATE KEY-----
b3BlbnNzaC1rZXktdjEAAAAABG5vbmUAAAAEbm9uZQAAAAAAAAABAAAAMwAAAAtzc2gtZW
QyNTUxOQAAACAdO+TwoMiyEFbhhPXFwpAbakb56sPCnWGaLWWm5OmumgAAAJhMGH44TBh+
OAAAAAtzc2gtZWQyNTUxOQAAACAdO+TwoMiyEFbhhPXFwpAbakb56sPCnWGaLWWm5Omumg
AAAEBdnxy999NiCDGaGasyjqWouWE4KnyFK5CZLKcPrdJR3B075PCgyLIQVuGE9cXCkBtq
Rvnqw8KdYZotZabk6a6aAAAAEWxlYXJuZXJAbGVhcm5iYXNoAQIDBA==
-----END OPENSSH PRIVATE KEY-----
EOF
echo 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB075PCgyLIQVuGE9cXCkBtqRvnqw8KdYZotZabk6a6a learner@learnbash' > .ssh/id_ed25519.pub
read -r type key _ < /etc/dropbear/dropbear_ed25519_host_key.pub
echo "web01 $type $key" > .ssh/known_hosts

# Not real pictures, but of different sizes.
awk 'BEGIN {
  srand(1614)
  for (i = 1; i <= 6; i++) {
    file = "pictures/lamp-" i ".jpg"
    printf "picture of lamp %d\n", i > file
    for (j = 0; j < 20 + i * 30; j++) printf "%08x%08x\n", rand() * 4000000000, rand() * 4000000000 > file
  }
  print "<h1>New lamps</h1>" > "lamps.html"
  for (i = 1; i <= 6; i++) print "<img src=\"pictures/lamp-" i ".jpg\" alt=\"Lamp " i "\">" > "lamps.html"
}'

host_names web01
useradd -m -s /bin/bash shop
cd /home/shop || exit 1
mkdir -p .ssh www/pictures reports
cp "$LEARNER_HOME/.ssh/id_ed25519.pub" .ssh/authorized_keys
echo '<h1>The shop</h1>' > www/index.html
echo 'picture of mugs' > www/pictures/mugs.jpg
awk 'BEGIN {
  print "day,visitors"
  for (d = 1; d <= 31; d++) printf "2027-01-%02d,%d\n", d, 410 + (d * 137) % 290
}' > reports/visitors.csv
echo "PS1='shop@web01:\w\\$ '" > .bash_profile   # the prompt of another machine
chmod 700 .ssh .
chmod 600 .ssh/authorized_keys
chown -R shop:shop .

mkdir -p "$EXPECTED"
cp reports/visitors.csv "$EXPECTED/"
cp -r "$LEARNER_HOME/pictures" "$LEARNER_HOME/lamps.html" "$EXPECTED/"
echo 'This is web01, the server of the shop.' > /etc/motd
start_ssh_server
fix_owner
chmod 700 "$LEARNER_HOME/.ssh"
chmod 600 "$LEARNER_HOME/.ssh/id_ed25519"
