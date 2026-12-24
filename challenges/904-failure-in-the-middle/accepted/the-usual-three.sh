cat > ~/sales.sh <<'EOF'
#!/bin/bash
set -euo pipefail
if ! ~/read-till "$1" | sort -nr > ~/sales-"$1".txt; then
  echo "Till $1: something is missing." >&2
  exit 1
fi
echo "Till $1: complete."
EOF
