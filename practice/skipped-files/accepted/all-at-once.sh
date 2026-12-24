cat > ~/archive-invoices.sh <<'EOF'
#!/bin/bash
moved=$(find ~/inbox -maxdepth 1 -type f -name '*.pdf' -printf . -exec mv -t ~/archive {} +)
echo "Archived: ${#moved}"
EOF
