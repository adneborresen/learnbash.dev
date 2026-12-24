cat > ~/parcel.sh <<'EOF'
#!/bin/bash
if [ "$1" -lt 20 ]; then
  echo "$1 kg: two people"
else
  echo "$1 kg: one person"
fi
EOF
