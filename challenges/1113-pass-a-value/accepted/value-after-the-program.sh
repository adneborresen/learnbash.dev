cat > ~/stops.sh <<'EOF'
#!/bin/bash
place="$1"
awk '$3 == p { print $0 }' FS=';' p="$place" ~/deliveries.txt
EOF
