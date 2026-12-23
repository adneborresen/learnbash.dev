# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
host_names shop.test
mkdir -p /srv/shop/cgi-bin
printf '<h1>The shop</h1>\n<p>Lamps, mugs and blankets.</p>\n' > /srv/shop/index.html
cat > /srv/shop/cgi-bin/checkout <<'EOF'
#!/bin/sh
printf 'Status: 503 Service Unavailable\nContent-Type: text/html\n\n<h1>Service Unavailable</h1>\n<p>We are sorry.</p>\n'
EOF
cat > /srv/shop/cgi-bin/search <<'EOF'
#!/bin/sh
printf 'Status: 500 Internal Server Error\nContent-Type: text/html\n\n<h1>Something went wrong</h1>\n'
EOF
chmod 755 /srv/shop/cgi-bin/*
cat > site-ok.sh <<'EOF'
#!/bin/bash
# Usage: ./site-ok.sh URL
# Says whether a website is all right.
if curl -s "$1" > /dev/null; then
  echo "OK"
else
  echo "PROBLEM"
  exit 1
fi
EOF
chmod 755 site-ok.sh
start_web_server /srv/shop 80
fix_owner
