cat > ~/welcome.sh <<'EOF'
#!/usr/bin/env bash
echo 'Welcome, '"$1"'! Your order ships to '"$2"'.'
EOF
