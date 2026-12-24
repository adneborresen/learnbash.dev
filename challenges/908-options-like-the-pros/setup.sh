# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > label.sh <<'EOF'
#!/bin/bash
# Prints labels: ./label.sh TEXT COPIES CAPITALS
# CAPITALS is yes or no.
text=$1
copies=$2
capitals=$3

if [[ $capitals == yes ]]; then
  text=${text^^}
fi
for (( i = 1; i <= copies; i++ )); do
  echo "[ $text ]"
done
EOF
chmod 755 label.sh
fix_owner
