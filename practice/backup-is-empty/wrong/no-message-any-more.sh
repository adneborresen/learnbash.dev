cat > ~/backup.sh <<'EOF'
#!/bin/bash
cd ~/shop/data/ || exit 1
[ -n "$(find . -type f)" ] || { echo "nothing to pack" >&2; exit 1; }
tar -czf ~/backups/shop-"$(date +%F)".tar.gz .
EOF
