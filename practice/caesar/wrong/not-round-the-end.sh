cat > ~/caesar.sh <<'EOF'
#!/bin/bash
[ "$1" = -d ] && { decode=1; shift; }
n=$1
case $n in [1-9] | 1[0-9] | 2[0-5]) ;; *) echo "Usage: ./caesar.sh [-d] NUMBER" >&2; exit 1 ;; esac
a=abcdefghijklmnopqrstuvwxyz
A=${a^^}
if [ -n "$decode" ]; then
  tr "${a:n}" "$a" | tr "${A:n}" "$A"
else
  tr "$a" "${a:n}" | tr "$A" "${A:n}"
fi
EOF
