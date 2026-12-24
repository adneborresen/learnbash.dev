cat > ~/slip.sh <<'EOF'
#!/bin/bash
set -euo pipefail
order=$1
list=$(mktemp /tmp/slip-XXXXXX)
grep "^$order " ~/orders.txt | cut -d " " -f 2- | sort > "$list"
~/print-slip "$order" "$list"
rm -f "$list"
EOF
