cat > ~/todo.sh <<'EOF'
#!/bin/bash
# A to-do list with one task per line: todo.sh add TEXT | list | done NUMBER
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
    if [ ! -s "$file" ]; then
      echo "Nothing to do"
      exit 0
    fi
    number=1
    while IFS= read -r task; do
      printf '%d. %s\n' "$number" "$task"
      number=$((number + 1))
    done < "$file"
    ;;

  done)
    [ $# -eq 2 ] || usage
    count=0
    [ ! -f "$file" ] || count=$(wc -l < "$file")
    if ! [[ $2 =~ ^[1-9][0-9]*$ ]] || (( $2 > count )); then
      echo "There is no task number $2." >&2
      exit 1
    fi
    task=$(sed -n "${2}p" "$file")
    sed -i "${2}d" "$file"
    printf 'Done: %s\n' "$task"
    ;;

  *) usage ;;
esac
EOF
chmod +x ~/todo.sh
./todo.sh add "Buy stamps"
./todo.sh list
# shellcheck disable=SC1010 # an argument, not the end of a loop
./todo.sh done 2
./todo.sh list
