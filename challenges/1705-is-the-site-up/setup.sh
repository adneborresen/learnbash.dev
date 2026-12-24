# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
mkdir -p /srv/shop/cgi-bin
# The website answers with the status that is in ~/pretend.txt.
cat > /srv/shop/cgi-bin/index.cgi <<'EOF'
#!/bin/sh
read -r status < /home/learner/pretend.txt
if [ "$status" = slow ]; then
  sleep 60
  status=200
fi
printf 'Status: %s Pretended\r\nContent-Type: text/plain\r\n\r\nThis is the website of the shop, with status %s.\n' "$status" "$status"
EOF
chmod 755 /srv/shop/cgi-bin/index.cgi
host_names shop.test
start_web_server /srv/shop 80

cd "$LEARNER_HOME" || exit 1
echo 200 > pretend.txt
cat > send-text.sh <<'EOF'
#!/bin/bash
# Sends a text message to whoever is on duty: ./send-text.sh "MESSAGE"
# On this machine the phone is only a file, ~/phone.txt.
echo "$(date '+%F %H:%M')  $1" >> ~/phone.txt
EOF
chmod 755 send-text.sh
fix_owner
