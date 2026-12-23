cat > ~/label.sh <<'EOF'
#!/bin/bash
# Prints labels: ./label.sh [-u] [-n COPIES] TEXT
usage() {
  echo "Usage: $0 [-u] [-n COPIES] TEXT" >&2
  exit 2
}

copies=1
capitals=no
while getopts "un:" option; do
  case $option in
    u) capitals=yes ;;
    n) copies=$OPTARG ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))

if (( $# != 1 )); then
  usage
fi
text=$1

if [[ $capitals == yes ]]; then
  text=${text^^}
fi
for (( i = 1; i <= copies; i++ )); do
  echo "[ $text ]"
done
EOF
./label.sh "Fragile glass"
./label.sh -n 3 Mugs
./label.sh -n 2 -u "Tea tins"
./label.sh -x Mugs
