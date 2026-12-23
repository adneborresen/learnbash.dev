cat > ~/prepare.sh <<'EOF'
#!/bin/bash
set -euo pipefail
for folder in ~/packing ~/packing/slips; do
  if [ ! -d "$folder" ]; then
    mkdir "$folder"
  fi
done
if ! grep "^printer=" ~/settings.conf > /dev/null; then
  echo "printer=table-2" >> ~/settings.conf
elif ! grep "^printer=table-2$" ~/settings.conf > /dev/null; then
  echo "printer=table-2" >> ~/settings.conf
fi
cp ~/address-label.txt ~/packing/
echo "This computer is ready."
EOF
