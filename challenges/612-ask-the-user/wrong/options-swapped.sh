cat > ~/add-share.sh <<'EOF'
#!/bin/bash
read -p -r "Shared folder: " folder
echo "$folder" >> ~/shares.txt
echo "Saved: $folder"
EOF
