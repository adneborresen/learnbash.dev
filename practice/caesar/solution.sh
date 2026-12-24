cat > ~/caesar.sh <<'EOF'
#!/bin/bash
# Usage: ./caesar.sh [-d] NUMBER < TEXT
decode=no
if [ "$1" = -d ]; then
  decode=yes
  shift
fi

n=$1
if [[ ! $n =~ ^([1-9]|1[0-9]|2[0-5])$ ]]; then
  echo "Usage: ./caesar.sh [-d] NUMBER < TEXT   (NUMBER is 1 to 25)" >&2
  exit 1
fi

alphabet=abcdefghijklmnopqrstuvwxyz
moved=${alphabet:n}${alphabet:0:n}
if [ "$decode" = yes ]; then
  tr "$moved${moved^^}" "$alphabet${alphabet^^}"
else
  tr "$alphabet${alphabet^^}" "$moved${moved^^}"
fi
EOF
echo 'Meet me at 6, Zoe.' | ./caesar.sh 3
./caesar.sh -d 7 < letter.txt
