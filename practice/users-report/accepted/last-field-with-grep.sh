cat > ~/users.sh <<'EOF'
#!/bin/bash
set -o pipefail
grep -Ev ':[^:]*/(nologin|false)$' "${1:-/etc/passwd}" | grep -E '^[^:]*:[^:]*:[0-9]{4,}:' |
  cut -d : -f 1,3,6 | tr : ' ' | sort -n -k 2 || exit 1
EOF
