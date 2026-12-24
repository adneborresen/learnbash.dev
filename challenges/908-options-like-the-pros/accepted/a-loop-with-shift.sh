cat > ~/label.sh <<'EOF'
#!/bin/bash
usage() { echo "Usage: ${0##*/} [-u] [-n COPIES] TEXT" >&2; exit 2; }
copies=1 capitals=no
while [[ ${1-} == -* ]]; do
  case $1 in
    -u) capitals=yes ;;
    -n) copies=${2-}; shift ;;
    -un) capitals=yes; copies=${2-}; shift ;;
    *) usage ;;
  esac
  shift || usage
done
[ $# -eq 1 ] && [ -n "$copies" ] || usage
text=$1
[ "$capitals" = no ] || text=${text^^}
for (( i = 0; i < copies; i++ )); do echo "[ $text ]"; done
EOF
