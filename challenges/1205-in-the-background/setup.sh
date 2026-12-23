# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > previews.sh <<'EOF'
#!/bin/bash
# Makes a small preview of every picture of the new collection.
echo "Making 900 previews. This takes about an hour."
for ((number = 1; number <= 900; number++)); do
  sleep 4        # a picture takes its time
  echo "Preview $number of 900 is ready."
done
EOF
chmod 755 previews.sh
keep previews.sh
fix_owner
