cat > ~/parcels.sh <<'EOF'
#!/bin/bash
awk -F ";" '{ split($3, name, " ")
  printf "%s to %s (%s): Hello %s, your parcel is on its way.\n", $1, $4, ($2 == "" ? "private" : $2), name[1] }' ~/parcels.txt
EOF
