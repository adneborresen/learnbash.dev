cat > ~/todo.sh <<'EOF'
#!/bin/bash
cd || exit 1
usage="Usage: ./todo.sh add TEXT | list | done NUMBER"
if [[ $# -eq 2 && $1 == add && -n $2 ]]; then
  cat <<< "$2" >> todo.txt
  cat <<< "Added: $2"
elif [[ $# -eq 1 && $1 == list ]]; then
  if [ -s todo.txt ]; then
    awk '{ print NR ". " $0 }' todo.txt
  else
    echo "Nothing to do"
  fi
elif [[ $# -eq 2 && $1 == "done" ]]; then
  case $2 in
    "" | *[!0-9]* | 0*) echo "Not the number of a task: $2" >&2; exit 1 ;;
  esac
  if [ ! -f todo.txt ] || [ "$2" -gt "$(wc -l < todo.txt)" ]; then
    echo "So many tasks? There is no number $2." >&2
    exit 1
  fi
  awk -v n="$2" 'NR == n { print "Done: " $0 }' todo.txt
  new=$(mktemp)
  awk -v n="$2" 'NR != n' todo.txt > "$new" && cat "$new" > todo.txt
  rm "$new"
else
  echo "$usage" >&2
  exit 2
fi
EOF
chmod +x ~/todo.sh
