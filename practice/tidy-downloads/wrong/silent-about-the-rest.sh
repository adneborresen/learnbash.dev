cat > ~/tidy.sh <<'EOF'
#!/bin/bash
[ -d "$1" ] || { echo "Not a folder: $1" >&2; exit 1; }
cd "$1" || exit 1
for file in *; do
  [ -f "$file" ] || continue
  case "${file,,}" in
    *.jpg | *.jpeg | *.png | *.gif) target=pictures ;;
    *.pdf | *.txt | *.docx) target=documents ;;
    *.zip | *.gz) target=archives ;;
    *) continue ;;
  esac
  [ -d "$target" ] && [ -e "$target/$file" ] && continue
  mkdir -p "$target"
  mv -- "$file" "$target/"
done
EOF
