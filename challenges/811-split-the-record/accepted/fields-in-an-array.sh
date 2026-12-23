cat > ~/parcels.sh <<'EOF'
#!/bin/bash
while IFS=";" read -r -a field; do
  company=${field[1]}
  if [[ -z $company ]]; then
    company=private
  fi
  echo "${field[0]} to ${field[3]} ($company): Hello ${field[2]%% *}, your parcel is on its way."
done < ~/parcels.txt
EOF
