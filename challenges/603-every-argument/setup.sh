# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir outbox
photos=(kettle.jpg teapot.jpg tray.jpg blue.jpg "blue mug.jpg" "mug (2).jpg" "cups, set of 4.jpg")
for photo in "${photos[@]}"; do printf 'photo of: %s\n' "${photo%.jpg}" > "$photo"; done
cat > send.sh <<'EOF'
#!/bin/bash
cp "$1" ~/outbox/
echo "Photos sent: 1"
EOF
chmod 755 send.sh
fix_owner
