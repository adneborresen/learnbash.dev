cat > ~/caesar.sh <<'EOF'
#!/bin/bash
back=
while getopts d opt; do
  case $opt in d) back=1 ;; *) exit 1 ;; esac
done
shift $((OPTIND - 1))
if ! [ "$1" -ge 1 ] 2> /dev/null || ! [ "$1" -le 25 ]; then
  echo "The number must be between 1 and 25." >&2
  exit 1
fi
n=$1
[ -n "$back" ] && n=$((26 - n))
low=$(printf %s {a..z}); up=$(printf %s {A..Z})
tr "$low$up" "${low:n}${low:0:n}${up:n}${up:0:n}"
EOF
