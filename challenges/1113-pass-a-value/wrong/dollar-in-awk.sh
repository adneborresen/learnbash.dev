cat > ~/stops.sh <<'EOF'
#!/bin/bash
awk -F ';' -v town="$1" '$3 == $town' ~/deliveries.txt
EOF
