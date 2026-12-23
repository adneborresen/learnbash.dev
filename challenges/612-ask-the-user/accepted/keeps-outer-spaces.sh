cat > ~/add-share.sh <<'EOF'
#!/bin/bash
IFS= read -rp 'Shared folder: ' folder
printf '%s\n' "$folder" | tee -a ~/shares.txt > /dev/null
printf 'Saved: %s\n' "$folder"
EOF
