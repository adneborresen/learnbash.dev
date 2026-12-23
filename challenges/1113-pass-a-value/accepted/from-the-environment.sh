cat > ~/stops.sh <<'EOF'
#!/bin/bash
export TOWN=$1
awk -F ';' '$3 == ENVIRON["TOWN"] { print }' ~/deliveries.txt
EOF
