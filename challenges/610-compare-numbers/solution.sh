cat ~/parcel.sh
cat > ~/parcel.sh <<'EOF'
#!/bin/bash
if (( $1 > 20 )); then
  echo "$1 kg: two people"
else
  echo "$1 kg: one person"
fi
EOF
./parcel.sh 9
./parcel.sh 20
./parcel.sh 21
./parcel.sh 100
