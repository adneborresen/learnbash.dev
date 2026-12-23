./leftovers.sh
cat > ~/leftovers.sh <<'EOF'
#!/bin/bash
find /srv/photos -name '*.part' 2> /dev/null
EOF
./leftovers.sh
