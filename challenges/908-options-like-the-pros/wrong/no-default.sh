cat > ~/label.sh <<'EOF'
#!/bin/bash
capitals=no
while getopts "un:" option; do
  case $option in
    u) capitals=yes ;;
    n) copies=$OPTARG ;;
    *) echo "Usage: $0 [-u] [-n COPIES] TEXT" >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
text=$1
if [[ $capitals == yes ]]; then
  text=${text^^}
fi
for (( i = 1; i <= copies; i++ )); do
  echo "[ $text ]"
done
EOF
