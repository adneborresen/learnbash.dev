cat > ~/watch-site.sh <<'EOF'
#!/bin/bash
# Asks a website once and sends a text message if it went down or came back.
if [ $# -ne 1 ]; then
  echo "Usage: $0 URL" >&2
  exit 2
fi
url=$1

# This file exists as long as the site is down. A name can't have a / in it.
mkdir -p ~/.sites-down
down=~/.sites-down/${url//\//_}

status=$(curl -s -m 5 -o /dev/null -w '%{http_code}' "$url") || status="no answer"

if [ "$status" = 200 ]; then
  if [ -f "$down" ]; then
    ~/send-text.sh "UP: $url"
    rm "$down"
  fi
  exit 0
fi

if [ ! -f "$down" ]; then
  ~/send-text.sh "DOWN: $url ($status)"
  echo "$status" > "$down"
fi
exit 1
EOF
chmod +x ~/watch-site.sh
./watch-site.sh http://shop.test/
echo 503 > ~/pretend.txt
./watch-site.sh http://shop.test/
./watch-site.sh http://shop.test/
echo 200 > ~/pretend.txt
./watch-site.sh http://shop.test/
cat ~/phone.txt
