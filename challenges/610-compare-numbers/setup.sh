# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > parcel.sh <<'EOF'
#!/bin/bash
if [[ $1 > 20 ]]; then
  echo "$1 kg: two people"
else
  echo "$1 kg: one person"
fi
EOF
chmod 755 parcel.sh
fix_owner
