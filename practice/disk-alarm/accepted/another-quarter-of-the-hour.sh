cat > ~/disk-alarm.sh <<'EOF'
#!/bin/bash
set -euo pipefail
usage() { echo "Usage: $0 LIMIT FOLDER" >&2; exit 2; }
[[ $# == 2 && -e $2 ]] || usage
mapfile -t lines < <(df --output=pcent,target "$2")
read -r p mount <<< "${lines[1]}"
p=${p%\%}
if (( p > $1 )); then
  printf '%s (on %s) is %d%% full, limit %d%%\n' "$2" "$mount" "$p" "$1" >&2
  exit 1
fi
EOF
crontab - <<< '5-59/15 * * * * $HOME/disk-alarm.sh 80 /srv/photos'
