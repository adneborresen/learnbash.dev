cat > ~/stops.sh <<'EOF'
#!/bin/bash
# Prints the deliveries for one town, for example: ./stops.sh Leeds
awk -F ';' -v town="$1" '$3 == town' ~/deliveries.txt
EOF
./stops.sh Newport
./stops.sh "Milton Keynes"
