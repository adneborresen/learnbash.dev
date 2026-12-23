cat > ~/stops.sh <<'EOF'
#!/bin/bash
town=$1
awk -F ';' '$3 == "$town"' ~/deliveries.txt
EOF
