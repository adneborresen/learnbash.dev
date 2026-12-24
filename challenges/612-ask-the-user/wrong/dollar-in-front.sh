cat > ~/add-share.sh <<'EOF'
#!/bin/bash
read -r -p "Shared folder: " $folder
echo "$folder" >> ~/shares.txt
echo "Saved: $folder"
EOF
