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
    printf '%s\n' "$2" >> "$file"
    printf 'Added: %s\n' "$2"
    ;;
  list)
    [ $# -eq 1 ] || usage
    if [ -s "$file" ]; then awk '{ print NR ". " $0 }' "$file"; else echo "Nothing to do"; fi
    ;;
  done)
    [ $# -eq 2 ] || usage
    task=$(sed -n "${2}p" "$file")
    if [ -z "$task" ]; then
      echo "There is no task number $2." >&2
      exit 1
    fi
    sed -i "${2}d" "$file"
    printf 'Done: %s\n' "$task"
    ;;
  *) usage ;;
esac
EOF
chmod +x ~/todo.sh
