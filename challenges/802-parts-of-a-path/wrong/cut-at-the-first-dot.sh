cat > ~/preview.sh <<'EOF'
#!/bin/bash
file=${1##*/}
file=${file%%.*}.jpg
folder=${1%/*}
cp "$1" "$folder/small-$file"
echo "Made small-$file in $folder"
EOF
