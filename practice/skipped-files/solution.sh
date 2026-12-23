./archive-invoices.sh
ls ~/inbox
cat > ~/archive-invoices.sh <<'EOF'
#!/bin/bash
# Moves the invoices (*.pdf) from ~/inbox to ~/archive, every evening.
# Other files and folders stay in the inbox.

cd ~/inbox || exit 1
count=0
for file in ./*.pdf; do
  [ -f "$file" ] || continue
  mv "$file" ~/archive/ && count=$((count + 1))
done
echo "Archived: $count"
EOF
./archive-invoices.sh
ls ~/inbox ~/archive
