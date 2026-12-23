cat > ~/todo.sh <<'EOF'
#!/bin/bash
list=~/todo.txt
usage() { echo "Usage: ./todo.sh add TEXT | list | done NUMBER" >&2; exit 2; }
if [ $# -eq 0 ]; then usage; fi
case "$1" in
  add)
    if [ $# -ne 2 ] || [ "$2" = "" ]; then usage; fi
    echo "$2" >> $list && echo "Added: $2" ;;
  list)
    if [ $# -ne 1 ]; then usage; fi
    if [ -f $list ] && [ "$(wc -l < $list)" -gt 0 ]; then
      grep -n '' $list | sed 's/:/. /'
    else
      echo "Nothing to do"
    fi ;;
  done)
    if [ $# -ne 2 ]; then usage; fi
    if [ ! -f $list ] || ! grep -qE '^[0-9]+$' <<< "$2" || [ "$2" -lt 1 ] || [ "$2" -gt "$(wc -l < $list)" ]; then
      echo "No task has the number $2" >&2
      exit 1
    fi
    echo "Done: $(head -n "$2" $list | tail -n 1)"
    { head -n $(($2 - 1)) $list; tail -n +$(($2 + 1)) $list; } > $list.new
    mv $list.new $list ;;
  *) usage ;;
esac
EOF
chmod +x ~/todo.sh
