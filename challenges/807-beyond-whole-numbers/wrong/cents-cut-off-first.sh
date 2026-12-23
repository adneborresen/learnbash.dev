cat > ~/unit-price.sh <<'EOF'
#!/bin/bash
euros=${1%.*}
echo "$((euros / $2)) EUR each"
EOF
