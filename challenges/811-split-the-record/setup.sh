# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > parcels.txt <<'EOF'
20411;Bakken & Sons;Ingrid Bakken;Oslo
20412;;Thandi Nkosi;Cape Town
20413;Rossi Tea;Paolo Rossi;Turin
20415;;Li Wei;New York
20418;Hotel Miramar;Lucia Ortega Ruiz;San Sebastian
EOF
cat > parcels.sh <<'EOF'
#!/bin/bash
# Prints a message for every parcel in ~/parcels.txt.
while read -r number company customer city; do
  read -r first rest <<< "$customer"
  echo "$number to $city (${company:-private}): Hello $first, your parcel is on its way."
done < ~/parcels.txt
EOF
chmod 755 parcels.sh
keep parcels.txt
fix_owner
