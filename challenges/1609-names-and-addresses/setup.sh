# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
allow_sudo
# No answer from the DNS here. Without this, every question about an unknown name takes ten seconds.
echo 'options timeout:1 attempts:1' > /etc/resolv.conf
cat >> /etc/hosts <<'EOF'

# in the shop
127.0.0.41	till.test till
127.0.0.42	labels.test
127.0.0.43	old-stock.test
EOF
cat > new-system.txt <<'EOF'
The new stock system

name:      stock.test   (in the DNS from Monday)
address:   127.0.0.44
replaces:  old-stock.test, 127.0.0.43, which stays until the end of the month
page:      http://stock.test/
EOF
mkdir -p /srv/stock /srv/old-stock "$EXPECTED"
printf '<h1>Stock, new system</h1>\n<p>Welcome, Chinedu. 2 418 articles moved over.</p>\n' > /srv/stock/index.html
printf '<h1>Stock</h1>\n<p>This system will be switched off at the end of the month.</p>\n' > /srv/old-stock/index.html
cp /etc/hosts "$EXPECTED/hosts"
# Every address that begins with 127 is this machine itself.
busybox-extras httpd -p 127.0.0.44:80 -u nobody -h /srv/stock
busybox-extras httpd -p 127.0.0.43:80 -u nobody -h /srv/old-stock
fix_owner
