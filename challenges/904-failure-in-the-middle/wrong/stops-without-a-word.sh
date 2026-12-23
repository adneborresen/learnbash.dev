cat > ~/sales.sh <<'EOF'
#!/bin/bash
set -e
set -o pipefail
~/read-till "$1" | sort -nr > ~/sales-"$1".txt
echo "Till $1: complete."
EOF
