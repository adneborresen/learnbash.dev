cat > ~/reserve.sh <<'EOF'
#!/bin/bash
echo "Reserved: ${2:-1} x $1, for ${3:-7} days"
EOF
