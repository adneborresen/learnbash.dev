cat > ~/stops.sh <<'EOF'
#!/bin/bash
grep ";$1;[0-9]*$" ~/deliveries.txt
EOF
