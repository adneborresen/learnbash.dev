cat > ~/preview.sh <<'EOF'
#!/bin/bash
# Makes a copy of a photo for the website's preview.
file=${1##*/}
folder=${1%/*}
cp "$1" "$folder/small-$file"
echo "Made small-$file in $folder"
EOF
./preview.sh photos/kitchen/mug.jpg
./preview.sh "photos/garden/2027/spring/watering can.v2.jpg"
ls ~/photos/kitchen
