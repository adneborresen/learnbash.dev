cat > ~/rename-photos.sh <<'EOF'
#!/bin/bash
shopt -s nullglob nocaseglob
show=0
[ "$1" = "-n" ] && show=1 && shift
[ -d "$1" ] || { echo "Usage: ./rename-photos.sh [-n] FOLDER" >&2; exit 1; }
cd -- "$1" || exit 1
declare -A taken
for f in *.jpg; do [ -f "$f" ] && taken[$f]=1; done
for f in *.jpg; do
  [ -f "$f" ] && printf '%s\t%s\n' "$(date -r "$f" '+%s %F')" "$f"
done | sort -n | {
  while IFS=$'\t' read -r when f; do
    day=${when#* }
    case $f in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]_[0-9][0-9][0-9].jpg) continue ;; esac
    i=1
    name=${day}_001.jpg
    while [ -n "${taken[$name]}" ]; do
      i=$((i + 1))
      name=${day}_$(printf %03d "$i").jpg
    done
    taken[$name]=1
    printf '%s -> %s\n' "$f" "$name"
    if [ "$show" = 0 ]; then mv -n "$f" "$name"; fi
  done
}
EOF
