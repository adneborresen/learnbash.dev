cat > ~/tidy.sh <<'EOF'
#!/bin/bash
# Usage: ./tidy.sh FOLDER
if [ ! -d "$1" ]; then
  echo "Not a folder: $1" >&2
  exit 1
fi
cd "$1" || exit 1

for file in *; do
  [ -f "$file" ] || continue
  case "${file,,}" in
    *.jpg | *.jpeg | *.png | *.gif) target=pictures ;;
    *.pdf | *.txt | *.docx) target=documents ;;
    *.zip | *.gz) target=archives ;;
    *) continue ;;
  esac
  mkdir -p "$target"
  if [ -e "$target/$file" ]; then
    echo "Already there: $file" >&2
  else
    mv -- "$file" "$target/"
  fi
done
EOF
./tidy.sh downloads
ls -R downloads
