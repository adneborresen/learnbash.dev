cat > ~/users.sh <<'EOF'
#!/bin/bash
# Usage: ./users.sh [FILE]
file=${1:-/etc/passwd}
if [ ! -r "$file" ]; then
  echo "Can't read $file" >&2
  exit 1
fi

while IFS=: read -r name _ id _ _ home shell || [ -n "$name" ]; do
  ((id >= 1000)) || continue
  case $shell in
    */nologin | */false) continue ;;
  esac
  echo "$name $id $home"
done < "$file" | sort -k 2,2n
EOF
./users.sh office.passwd
./users.sh
