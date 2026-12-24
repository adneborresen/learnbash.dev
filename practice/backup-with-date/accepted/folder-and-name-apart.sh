cat > ~/keep <<'EOF'
#!/bin/bash
set -eu
file=${1:?Which file?}
folder=$(dirname "$file")
name=$(basename "$file")
printf -v today '%(%Y-%m-%d)T' -1
new=$folder/$name.$today
if [ -e "$new" ]; then
  echo "$new exists, nothing done." >&2
  exit 1
fi
cp -p "$file" "$new" || exit 1
echo "$1.$today"
EOF
