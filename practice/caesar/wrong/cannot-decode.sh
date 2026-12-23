cat > ~/caesar.sh <<'EOF'
#!/bin/bash
n=${1#-d}
[ "$1" = -d ] && n=$2
case $n in [1-9] | 1[0-9] | 2[0-5]) ;; *) echo "Usage: ./caesar.sh [-d] NUMBER" >&2; exit 1 ;; esac
a=abcdefghijklmnopqrstuvwxyz
b=${a:n}${a:0:n}
tr "$a${a^^}" "$b${b^^}"
EOF
