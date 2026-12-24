cat > ~/leftovers.sh <<'EOF'
#!/bin/bash
cd /srv/photos
find . -name "*.part" 2>/dev/null
EOF
