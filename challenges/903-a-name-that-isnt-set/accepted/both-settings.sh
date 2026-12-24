cat > ~/forget.sh <<'EOF'
#!/bin/bash
set -eu
customer="$1"
folder="$HOME/customers/${customer:?}"
cd "$folder" || exit 1
rm -r "$folder"
echo "Forgotten: $customer"
EOF
