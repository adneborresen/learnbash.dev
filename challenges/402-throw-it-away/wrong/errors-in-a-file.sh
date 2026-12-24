cat > ~/leftovers.sh <<'EOF'
#!/bin/bash
find /srv/photos -name '*.part' 2> errors.txt
EOF
