cat > ~/preview.sh <<'EOF'
#!/bin/bash
file=$(echo "$1" | cut -d / -f 3)
folder=$(echo "$1" | cut -d / -f 1,2)
cp "$1" "$folder/small-$file"
echo "Made small-$file in $folder"
EOF
