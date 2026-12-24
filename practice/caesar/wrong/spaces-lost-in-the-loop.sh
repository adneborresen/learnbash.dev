cat > ~/caesar.sh <<'EOF'
#!/bin/bash
[ "$1" = -d ] && { decode=1; shift; }
n=$1
case $n in [1-9] | 1[0-9] | 2[0-5]) ;; *) echo "Usage: ./caesar.sh [-d] NUMBER" >&2; exit 1 ;; esac
a=abcdefghijklmnopqrstuvwxyz
[ -n "$decode" ] && n=$((26 - n))
b=${a:n}${a:0:n}
while read line || [ -n "$line" ]; do
  echo "$line" | tr "$a${a^^}" "$b${b^^}"
done
EOF
