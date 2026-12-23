cat > ~/stops.sh <<'EOF'
#!/bin/bash
grep "$1" ~/deliveries.txt
EOF
