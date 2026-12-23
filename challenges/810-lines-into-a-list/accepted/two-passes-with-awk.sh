cat > ~/box-labels.sh <<'EOF'
#!/bin/bash
total=$(grep -c '' "$1")
awk -v total="$total" '{ print "Box " NR " of " total ": " $0 }' "$1"
EOF
