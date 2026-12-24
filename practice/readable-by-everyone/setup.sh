# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p servers/{web01,mail,backup,web02.key} servers/shop/.ssh "servers/db01/old keys" "$EXPECTED"
# Permissions now, permissions afterwards, name.
while read -r now later name; do
  [ -d "servers/$name" ] || printf 'not a real key, only for this exercise: %s\n' "$name" > "servers/$name"
  # 644 and 755 are what new files and folders get anyway.
  [ "$now" = 644 ] || [ -d "servers/$name" ] || chmod "$now" "servers/$name"
  printf '%s %s\n' "$later" "$name" >> "$EXPECTED/permissions"
done <<'EOF'
755 755 .
644 600 web01/web01.key
644 644 web01/web01.pub
600 600 db01/db01.key
644 644 db01/db01.pub
604 600 db01/old keys/db01 2024.key
400 400 mail/mail.key
640 640 backup/backup.key
644 644 backup/backup.pub
666 600 shop/.ssh/deploy.key
644 644 shop/.ssh/deploy.pub
444 600 shop/payment.key
755 600 admin.key
644 644 list-of-keys.txt
644 644 which.key.is.which.txt
644 644 web02.key/not installed yet.txt
755 755 web02.key
755 755 shop
700 700 shop/.ssh
755 755 db01/old keys
EOF
chmod 700 servers/shop/.ssh
fix_owner
