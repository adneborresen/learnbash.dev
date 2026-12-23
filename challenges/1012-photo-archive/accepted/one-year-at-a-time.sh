cat > ~/sort-photos.sh <<'EOF'
#!/bin/bash
i=0
for year in 2024 2025 2026; do
  mkdir -p ~/archive/$year
  while IFS= read -r -d '' photo; do
    new=~/archive/$year/$(basename "$photo")
    if [ -e "$new" ]; then i=$((i + 1)); new="${new%.*} copy $i.jpg"; fi
    mv "$photo" "$new"
  done < <(find ~/cards -type f -iname "$year-*.jpg" -not -path "*/previews/*" -print0)
done
EOF
chmod +x ~/sort-photos.sh
~/sort-photos.sh
