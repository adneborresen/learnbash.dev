cat > ~/caesar.sh <<'EOF'
#!/bin/bash
[ "$1" = -d ] && { decode=1; shift; }
[[ $1 =~ ^[0-9]+$ ]] || { echo "Usage: ./caesar.sh [-d] NUMBER" >&2; exit 1; }
n=$1
a=abcdefghijklmnopqrstuvwxyz
b=${a:n}${a:0:n}
if [ -n "$decode" ]; then tr "$b${b^^}" "$a${a^^}"; else tr "$a${a^^}" "$b${b^^}"; fi
EOF
