cat > ~/todo.sh <<'EOF'
#!/bin/bash
file=~/todo.txt
usage() {
  echo "Usage: $0 add TEXT | list | done NUMBER" >&2
  exit 2
}
case ${1-} in
  add)
    [ $# -eq 2 ] && [ -n "$2" ] || usage
    echo $2 >> "$file"
    echo Added: $2
    ;;
  list)
    [ $# -eq 1 ] || usage
    if [ -s "$file" ]; then awk '{ print NR ". " $0 }' "$file"; else echo "Nothing to do"; fi
    ;;
  done)
    [ $# -eq 2 ] || usage
    sed -n "${2}s/^/Done: /p" "$file"
    sed -i "${2}d" "$file"
    ;;
  *) usage ;;
esac
EOF
chmod +x ~/todo.sh
