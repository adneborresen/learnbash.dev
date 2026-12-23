# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf '%s\n' '\\warehouse\Pictures' '\\office\Returns' > shares.txt
cat > add-share.sh <<'EOF'
#!/bin/bash
folder=$1
echo "$folder" >> ~/shares.txt
echo "Saved: $folder"
EOF
chmod 755 add-share.sh
fix_owner
