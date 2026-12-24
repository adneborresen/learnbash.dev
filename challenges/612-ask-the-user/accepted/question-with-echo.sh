cat > ~/add-share.sh <<'EOF'
#!/bin/bash
echo -n "Shared folder: "
read -r answer
echo "$answer" >> "$HOME/shares.txt"
echo "Saved: $answer"
EOF
