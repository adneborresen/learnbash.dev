cat > ~/parcel.sh <<'EOF'
#!/bin/bash
if [[ $1 -le 20 ]]; then
  echo "$1 kg: one person"
else
  echo "$1 kg: two people"
fi
EOF
