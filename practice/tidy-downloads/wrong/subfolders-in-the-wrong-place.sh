cat > ~/tidy.sh <<'EOF'
#!/bin/bash
[ -d "$1" ] || { echo "Not a folder: $1" >&2; exit 1; }
for file in "$1"/*; do
  [ -f "$file" ] || continue
  case "${file,,}" in
    *.jpg | *.jpeg | *.png | *.gif) target=pictures ;;
    *.pdf | *.txt | *.docx) target=documents ;;
    *.zip | *.gz) target=archives ;;
    *) continue ;;
  esac
  mkdir -p "$target"
  if [ -e "$target/${file##*/}" ]; then echo "Already there: ${file##*/}" >&2; else mv "$file" "$target/"; fi
done
EOF
