cat > ~/kinds.sh <<'EOF'
#!/bin/bash
shopt -s nullglob
[[ -d $1 ]] || { echo "Usage: ./kinds.sh FOLDER" >&2; exit 1; }
cd "$1" || exit 1
declare -A count
for f in *; do
  [[ -f $f ]] || continue
  kind=none
  [[ $f == *.* ]] && kind=${f##*.}
  kind=${kind,,}
  count[$kind]=$((${count[$kind]:-0} + 1))
done
for kind in "${!count[@]}"; do
  printf '%5d %s\n' "${count[$kind]}" "$kind"
done | sort -k1,1nr -k2,2
EOF
