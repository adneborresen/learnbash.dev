cat > ~/sales.sh <<'EOF'
#!/bin/bash
# Saves the sales of one till, highest first: ./sales.sh 1
set -o pipefail
if ~/read-till "$1" | sort -nr > ~/sales-"$1".txt; then
  echo "Till $1: complete."
else
  echo "Till $1: something is missing." >&2
  exit 1
fi
EOF
./sales.sh 1
./sales.sh 2
