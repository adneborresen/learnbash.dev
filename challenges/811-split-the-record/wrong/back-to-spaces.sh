cat > ~/parcels.sh <<'EOF'
#!/bin/bash
while read -r number company customer city; do
  read -r first rest <<< "$customer"
  echo "$number to $city (${company:-private}): Hello $first, your parcel is on its way."
done < <(tr ";" " " < ~/parcels.txt)
EOF
