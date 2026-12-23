cat > ~/leap-year.sh <<'EOF'
#!/bin/bash
[ "$1" -gt 0 ] 2> /dev/null || { echo "Not a year" >&2; exit 2; }
leap=no
if [ $(($1 % 400)) -eq 0 ]; then
  leap=yes
elif [ $(($1 % 100)) -eq 0 ]; then
  leap=no
elif [ $(($1 % 4)) -eq 0 ]; then
  leap=yes
fi
if [ "$leap" = yes ]; then
  echo "$1 is a leap year."
  exit 0
fi
echo "$1 is not a leap year."
exit 1
EOF
