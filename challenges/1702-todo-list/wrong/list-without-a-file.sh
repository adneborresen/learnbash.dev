cat > ~/todo.sh <<'EOF'
#!/bin/bash
case $1 in
  add)
    echo "$2" >> ~/todo.txt
    echo "Added: $2"
    ;;
  list)
    number=0
    while read -r task; do
      number=$((number + 1))
      echo "$number. $task"
    done < ~/todo.txt
    if (( number == 0 )); then
      echo "Nothing to do"
    fi
    ;;
  done)
    sed -n "${2}s/^/Done: /p" ~/todo.txt
    sed -i "${2}d" ~/todo.txt
    ;;
  *) echo "Usage: ./todo.sh add TEXT | list | done NUMBER" >&2; exit 2 ;;
esac
EOF
chmod +x ~/todo.sh
