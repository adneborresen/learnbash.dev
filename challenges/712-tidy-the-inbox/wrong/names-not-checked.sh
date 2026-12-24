cat > ~/tidy.sh <<'EOF'
#!/bin/bash
cd ~/inbox
moved=0
for file in *; do
  case $file in
    *.pdf) folder=documents ;;
    *.jpg | *.png) folder=pictures ;;
    *) continue ;;
  esac
  mv "$file" ~/"$folder"/
  echo "$file -> $folder/$file"
  moved=$((moved + 1))
done > ~/moved.txt
echo "Moved: $moved"
EOF
chmod u+x ~/tidy.sh
