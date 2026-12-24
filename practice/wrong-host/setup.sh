# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
allow_sudo
mkdir -p /srv/web01 /srv/web02
page() { printf '<!doctype html>\n<title>%s</title>\n<h1>%s</h1>\n<p>%s</p>\n' "$1" "$1" "$2"; }
page "The old shop" "Prices of last year: blanket 59, tea lights 6." > /srv/web01/index.html
page "The new shop" "Blanket 39, tea lights 4." > /srv/web02/index.html
mkdir -p "$EXPECTED"
cp /srv/web01/index.html "$EXPECTED/old.html"
cp /srv/web02/index.html "$EXPECTED/new.html"
# Two servers on one machine: every address that starts with 127 leads back to it.
busybox-extras httpd -p 127.0.0.11:80 -u nobody -h /srv/web01
busybox-extras httpd -p 127.0.0.12:80 -u nobody -h /srv/web02

cat >> /etc/hosts <<'EOF'

# our servers
127.0.0.11	web01 shop.test	# for the test in October
127.0.0.12	web02
127.0.0.21	db01
127.0.0.22	backup01

# the shop, since 1 December
127.0.0.12	shop.test
EOF
cat > servers.txt <<'EOF'
Our servers

web01     127.0.0.11   the old shop, still there for the accounts until March
web02     127.0.0.12   the new shop, http://shop.test/ since 1 December
db01      127.0.0.21   database
backup01  127.0.0.22   nightly copies
EOF
keep servers.txt
fix_owner
