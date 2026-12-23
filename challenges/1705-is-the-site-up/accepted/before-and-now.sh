cat > ~/watch-site.sh <<'EOF'
#!/bin/bash
set -euo pipefail
[ $# -eq 1 ] || { echo "Usage: $0 URL" >&2; exit 2; }

memory=$HOME/.watch-$(echo "$1" | sha256sum | cut -d ' ' -f 1)
before=up
[ ! -f "$memory" ] || before=$(cat "$memory")

now=down reason="no answer"
if headers=$(timeout 5 curl -s -D - -o /dev/null "$1"); then
  reason=$(head -n 1 <<< "$headers" | awk '{ print $2 }')
  if [ "$reason" = 200 ]; then now=up; fi
fi

case "$before $now" in
  "up down") "$HOME/send-text.sh" "DOWN: $1 ($reason)" ;;
  "down up") "$HOME/send-text.sh" "UP: $1" ;;
esac
echo "$now" > "$memory"
[ "$now" = up ]
EOF
chmod +x ~/watch-site.sh
