cat > ~/preview.sh <<'EOF'
#!/bin/bash
file=$(basename "$1")
folder=$(dirname "$1")
cp "$1" "$folder/small-$file"
echo "Made small-$file in $folder"
EOF
