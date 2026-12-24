cat > ~/rename-photos.sh <<'EOF'
#!/bin/bash
dry_run=""
[ "$1" = -n ] && { dry_run=yes; shift; }
[ -d "$1" ] || { echo "Not a folder: $1" >&2; exit 1; }
cd "$1" || exit 1
declare -A number
while read -r _ day old; do
  n=$((${number[$day]:-0} + 1))
  number[$day]=$n
  printf -v new '%s_%03d.jpg' "$day" "$n"
  echo "$old -> $new"
  [ -n "$dry_run" ] || mv "$old" "$new"
done < <(find . -maxdepth 1 -type f -iname '*.jpg' -printf '%T@ %TY-%Tm-%Td %f\n' | sort -n)
EOF
