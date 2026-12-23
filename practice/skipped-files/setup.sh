# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p "inbox/old scans" archive
for name in 2026-118 2026-121 linen postage; do echo "invoice: $name" > "archive/$name.pdf"; done
# What the script has left behind on other days, and three new ones.
for name in "Berg & Sons" "Oda Ceramics 12" "Oda Ceramics 13" "phone  bill" 2026-124 2026-125 harbour-paper; do
  echo "invoice: $name" > "inbox/$name.pdf"
done
echo "Ask Nikos about the scanner." > "inbox/to do.txt"
echo "scan" > "inbox/old scans/page 1.pdf"
cat > archive-invoices.sh <<'EOF'
#!/bin/bash
# Moves the invoices (*.pdf) from ~/inbox to ~/archive, every evening.
# Other files and folders stay in the inbox.

cd ~/inbox || exit 1
count=0
for file in $(ls); do
  [ -f "$file" ] || continue
  case $file in
    *.pdf) mv "$file" ~/archive/ && count=$((count + 1)) ;;
  esac
done
echo "Archived: $count"
EOF
chmod 755 archive-invoices.sh
fix_owner
