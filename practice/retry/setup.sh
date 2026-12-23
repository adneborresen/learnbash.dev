# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf 'article,price\nmug,8.50\nteapot,24.00\nkettle,39.00\n' > "price list.csv"
cat > upload.sh <<'EOF'
#!/bin/bash
# Sends a file to the partner's server, which only answers every third time.
file=$1
if [ ! -f "$file" ]; then
  echo "upload.sh: no such file: $file" >&2
  exit 3
fi
count=$(cat ~/.uploads 2> /dev/null)
count=$((count + 1))
echo "$count" > ~/.uploads
if ((count % 3 != 0)); then
  echo "upload.sh: the server doesn't answer" >&2
  exit 7
fi
echo "Sent: $file"
EOF
cat > retry <<'EOF'
#!/bin/bash
# Usage: ./retry TIMES COMMAND [ARGUMENT...]
EOF
chmod 755 upload.sh retry
fix_owner
