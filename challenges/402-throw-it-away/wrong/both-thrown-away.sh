cat > ~/leftovers.sh <<'EOF'
#!/bin/bash
find /srv/photos -name '*.part' > /dev/null 2> /dev/null
EOF
