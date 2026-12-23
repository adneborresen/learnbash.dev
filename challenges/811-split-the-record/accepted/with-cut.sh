cat > ~/parcels.sh <<'EOF'
#!/bin/bash
while IFS= read -r line; do
  number=$(echo "$line" | cut -d ";" -f 1)
  company=$(echo "$line" | cut -d ";" -f 2)
  first=$(echo "$line" | cut -d ";" -f 3 | cut -d " " -f 1)
  city=$(echo "$line" | cut -d ";" -f 4)
  echo "$number to $city (${company:-private}): Hello $first, your parcel is on its way."
done < ~/parcels.txt
EOF
