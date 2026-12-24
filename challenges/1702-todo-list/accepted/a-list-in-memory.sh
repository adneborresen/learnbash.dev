cat > ~/todo.sh <<'EOF'
#!/bin/bash
set -euo pipefail
list=$HOME/todo.txt
touch "$list"
mapfile -t tasks < "$list"

wrong_call() { echo "usage: ${0##*/} add TEXT | list | done NUMBER" >&2; exit 2; }

add_task() {
  [[ $# == 1 && -n $1 ]] || wrong_call
  printf '%s\n' "$1" >> "$list"
  printf 'Added: %s\n' "$1"
}

list_tasks() {
  (( $# == 0 )) || wrong_call
  (( ${#tasks[@]} > 0 )) || echo "Nothing to do"
  for i in "${!tasks[@]}"; do
    printf '%s. %s\n' "$((i + 1))" "${tasks[i]}"
  done
}

finish_task() {
  (( $# == 1 )) || wrong_call
  local i
  for i in "${!tasks[@]}"; do
    if [[ $((i + 1)) == "$1" ]]; then
      local text=${tasks[i]}
      unset "tasks[i]"
      if (( ${#tasks[@]} > 0 )); then printf '%s\n' "${tasks[@]}" > "$list"; else : > "$list"; fi
      printf 'Done: %s\n' "$text"
      return 0
    fi
  done
  echo "No task has the number \"$1\"" >&2
  exit 1
}

job=${1-}
[ $# -eq 0 ] || shift
case $job in
  add) add_task "$@" ;;
  list) list_tasks "$@" ;;
  done) finish_task "$@" ;;
  *) wrong_call ;;
esac
EOF
chmod +x ~/todo.sh
