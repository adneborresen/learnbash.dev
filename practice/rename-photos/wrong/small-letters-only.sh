cat > ~/rename-photos.sh <<'EOF'
#!/bin/bash
dry_run=""
[ "$1" = -n ] && { dry_run=yes; shift; }
[ -d "$1" ] || { echo "Not a folder: $1" >&2; exit 1; }
cd "$1" || exit 1
declare -A number
while read -r _ day old; do
  [[ $old =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{3}\.jpg$ ]] && continue
  n=${number[$day]:-0}
  while n=$((n + 1)); printf -v new '%s_%03d.jpg' "$day" "$n"; [ -e "$new" ]; do :; done
  number[$day]=$n
  echo "$old -> $new"
  [ -n "$dry_run" ] || mv "$old" "$new"
done < <(find . -maxdepth 1 -type f -name '*.jpg' -printf '%T@ %TY-%Tm-%Td %f\n' | sort -n)
EOF
