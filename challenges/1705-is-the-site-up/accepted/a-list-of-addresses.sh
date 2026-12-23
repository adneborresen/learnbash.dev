cat > ~/watch-site.sh <<'EOF'
#!/bin/bash
url=${1:-}
if [[ -z $url ]]; then echo "Usage: ./watch-site.sh URL" >&2; exit 2; fi
list=~/sites-that-are-down.txt
touch "$list"

if code=$(curl --silent --max-time 5 --output /dev/null --write-out '%{http_code}' "$url") && [[ $code == 200 ]]; then
  if grep -qxF "$url" "$list"; then
    ~/send-text.sh "UP: $url"
    others=$(grep -vxF "$url" "$list")
    echo "$others" > "$list"
  fi
else
  [[ $code != 000 ]] || code="no answer"
  if ! grep -qxF "$url" "$list"; then
    ~/send-text.sh "DOWN: $url ($code)"
    echo "$url" >> "$list"
  fi
  exit 1
fi
EOF
chmod +x ~/watch-site.sh
