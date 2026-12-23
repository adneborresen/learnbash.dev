# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir shop
echo '<h1>Tea, mugs and kettles</h1>' > shop/index.html
cat > start-shop.sh <<'EOF'
#!/bin/bash
# Starts the shop's web server on port 8080. It needs a moment before it answers.
sleep 5
exec busybox-extras httpd -f -p 127.0.0.1:8080 -h ~/shop
EOF
cat > wait-for-port.sh <<'EOF'
#!/bin/bash
# Usage: ./wait-for-port.sh PORT SECONDS
EOF
chmod 755 start-shop.sh wait-for-port.sh
fix_owner
