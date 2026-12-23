# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p .ssh new-site/pictures /tmp/old/pictures "$EXPECTED"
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

page() { printf '<!doctype html>\n<title>%s</title>\n<h1>%s</h1>\n<p>%s</p>\n' "$1" "$1" "$2" > "$3"; }
page "The shop" "New: blankets from the Faroe Islands." new-site/index.html
page "Lamps" "Desk lamps, floor lamps, and a lamp for the bath." new-site/lamps.html
page "Blankets" "Wool, and nothing but wool." new-site/blankets.html
page "Contact" "Phone +32 555 0119, on workdays from 9 to 17." new-site/contact.html
echo 'picture of a blanket' > new-site/pictures/blanket.jpg
echo '{"name":"shop","version":"4.2","built":{"by":"Duc","version":"118"}}' > new-site/version.json
page "The shop" "Everything for the winter." /tmp/old/index.html
page "Lamps" "Desk lamps and floor lamps." /tmp/old/lamps.html
page "Contact" "Phone +32 555 0118." /tmp/old/contact.html
page "Christmas sale" "Only until 24 December." /tmp/old/christmas-sale.html
echo 'picture of a candle' > /tmp/old/pictures/candle.jpg
echo '{"name":"shop","version":"4.1","built":{"by":"Henrike","version":"97"}}' > /tmp/old/version.json
printf 'http://shop.test/%s\n' "" lamps.html blankets.html contact.html pictures/blanket.jpg version.json > pages.txt
cp -r new-site pages.txt "$EXPECTED/"
{ echo "version 4.2"; sed 's/^/200 /' pages.txt; } > "$EXPECTED/report"

host_names web01 shop.test
useradd -m -s /bin/bash shop
mkdir /home/shop/.ssh
cp .ssh/id_ed25519.pub /home/shop/.ssh/authorized_keys
mv /tmp/old /home/shop/www
echo "PS1='shop@web01:\w\\$ '" > /home/shop/.bash_profile   # the prompt of another machine
chmod 711 /home/shop
chmod 700 /home/shop/.ssh
chmod 600 /home/shop/.ssh/authorized_keys
chown -R shop:shop /home/shop
echo 'This is web01, the server of the shop.' > /etc/motd
start_ssh_server
start_web_server /home/shop/www 80
fix_owner
chmod 700 .ssh
# The private key must be private. The page about blankets shouldn't be. (It is a new page: scp keeps the
# permissions of a file that is there already.)
chmod 600 .ssh/id_ed25519 new-site/blankets.html
