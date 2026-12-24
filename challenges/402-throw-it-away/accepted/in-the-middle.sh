cat > leftovers.sh <<'EOF'
#!/bin/bash
# Lists uploads that broke off.
cd /srv/photos
find /srv/photos 2>/dev/null -name "*.part"
EOF
