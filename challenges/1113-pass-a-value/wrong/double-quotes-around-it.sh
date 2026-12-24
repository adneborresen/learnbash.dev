cat > ~/stops.sh <<'EOF'
#!/bin/bash
awk -F ';' "$3 == \"$1\"" ~/deliveries.txt
EOF
