cat > ~/forget.sh <<'EOF'
#!/bin/bash
if [ -z "$1" ]; then
  echo "Whom should I forget?" >&2
  exit 1
fi
rm -rf "$HOME/customers/$1"
echo "Forgotten: $1"
EOF
