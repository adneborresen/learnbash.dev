cat > ~/label.sh <<'EOF'
#!/bin/bash
copies=1
capitals=no
if [[ $1 == -u ]]; then
  capitals=yes
  shift
fi
if [[ $1 == -n ]]; then
  copies=$2
  shift 2
fi
if [[ $1 == -* || $# != 1 ]]; then
  echo "Usage: $0 [-u] [-n COPIES] TEXT" >&2
  exit 2
fi
text=$1
if [[ $capitals == yes ]]; then
  text=${text^^}
fi
for (( i = 1; i <= copies; i++ )); do
  echo "[ $text ]"
done
EOF
