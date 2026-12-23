cat > ~/add-share.sh <<'EOF'
#!/bin/bash
read -r folder
echo "$folder" >> ~/shares.txt
echo "Saved: $folder"
EOF
