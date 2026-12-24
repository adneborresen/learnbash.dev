cat > ~/leftovers.sh <<'EOF'
#!/bin/bash
find /srv/photos -name '*.part' 2>&1 | grep -v "Permission denied"
EOF
