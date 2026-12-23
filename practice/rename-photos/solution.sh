cat > ~/rename-photos.sh <<'EOF'
#!/bin/bash
# Usage: ./rename-photos.sh [-n] FOLDER
#   -n   only show what would be renamed
dry_run=""
if [ "$1" = -n ]; then
  dry_run=yes
  shift
fi

folder=$1
if [ ! -d "$folder" ]; then
  echo "Not a folder: $folder" >&2
  exit 1
fi
cd "$folder" || exit 1

declare -A number   # the last number used on each day
while read -r _ day old; do
  # This one has its name already.
  [[ $old =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{3}\.jpg$ ]] && continue

  n=$((${number[$day]:-0} + 1))
  printf -v new '%s_%03d.jpg' "$day" "$n"
  while [ -e "$new" ]; do
    n=$((n + 1))
    printf -v new '%s_%03d.jpg' "$day" "$n"
  done
  number[$day]=$n

  echo "$old -> $new"
  [ -n "$dry_run" ] || mv -- "$old" "$new"
done < <(find . -maxdepth 1 -type f -iname '*.jpg' -printf '%T@ %TY-%Tm-%Td %f\n' | sort -n)
EOF
./rename-photos.sh -n photos
./rename-photos.sh photos
ls photos
