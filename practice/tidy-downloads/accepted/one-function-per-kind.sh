cat > ~/tidy.sh <<'EOF'
#!/bin/bash
shopt -s nullglob nocaseglob
folder=${1%/}
[ -d "$folder" ] || { echo "Usage: ./tidy.sh FOLDER" >&2; exit 1; }
sort_into() {
  local target=$folder/$1 path name
  shift
  for path in "$@"; do
    [ -f "$path" ] || continue
    [ -d "$target" ] || mkdir "$target"
    name=${path##*/}
    if [ -f "$target/$name" ]; then
      echo "Already there: $name" >&2
      continue
    fi
    mv -n "$path" "$target/$name"
    echo "$name -> $target"
  done
}
sort_into pictures "$folder"/*.jpg "$folder"/*.jpeg "$folder"/*.png "$folder"/*.gif
sort_into documents "$folder"/*.pdf "$folder"/*.txt "$folder"/*.docx
sort_into archives "$folder"/*.zip "$folder"/*.gz
EOF
