cat > ~/tidy.sh <<'EOF'
#!/bin/bash
cd ~/inbox
count=0
for file in *.pdf *.jpg *.png; do
  if [ ! -f "$file" ]; then continue; fi
  if [[ $file == *.pdf ]]; then folder=documents; ending=pdf
  elif [[ $file == *.jpg ]]; then folder=pictures; ending=jpg
  else folder=pictures; ending=png; fi
  name=$file
  i=1
  until [ ! -e "$HOME/$folder/$name" ]; do
    i=$((i + 1))
    name="${file%.$ending}-$i.$ending"
  done
  mv "$file" "$HOME/$folder/$name"
  echo "$file -> $folder/$name"
  count=$((count + 1))
done > "$HOME/moved.txt"
echo "Moved: $count"
EOF
chmod u+x ~/tidy.sh
