cat > ~/users.sh <<'EOF'
#!/bin/bash
file=${1:-/etc/passwd}
[ -r "$file" ] || { echo "Cannot read $file" >&2; exit 1; }
while IFS=: read -r name _ id _ _ home shell; do
  ((id >= 1000)) || continue
  [[ $shell == */nologin || $shell == */false ]] && continue
  echo "$name $id $home"
done < "$file" | sort -k 2n
EOF
