# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > standard.conf <<'EOF'
# Standard settings of the shop. Don't change this file:
# put what is different on your server into a file of its own.

# --- Network ---
port=8080
port_ssl=8443
host=localhost
#proxy=http://proxy.example/

# --- Pages ---
title=Tea, mugs & kettles
start_page=/index.html?lang=en&from=start
page_size=20

# --- Mail ---
sender=shop@example.com
signature=Your tea shop
EOF
cat > server.conf <<'EOF'
# web01, the server for the Portuguese shop
start_page=/index.html?lang=pt&from=start
host=web01
signature=
proxy=http://10.0.0.7:3128/
cache_folder=/var/cache/shop
EOF
cat > merge.sh <<'EOF'
#!/bin/bash
# Usage: ./merge.sh FIRST SECOND   (the second file wins)
EOF
chmod 755 merge.sh
fix_owner
