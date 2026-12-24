# shellcheck disable=SC2086
cat > ~/forget.sh <<'EOF'
#!/bin/bash
set -u
customer=$1
cd ~/customers || exit 1
rm -rf $customer
echo "Forgotten: $customer"
EOF
