cat > ~/caesar.sh <<'EOF'
#!/bin/bash
sign=1
[ "$1" = "-d" ] && { sign=-1; shift; }
case $1 in
  [1-9] | 1[0-9] | 2[0-5]) n=$1 ;;
  *) echo "Usage: ./caesar.sh [-d] 1-25" >&2; exit 1 ;;
esac
awk -v n=$((sign * n + 26)) 'BEGIN { low = "abcdefghijklmnopqrstuvwxyz"; up = toupper(low) }
{
  result = ""
  for (i = 1; i <= length($0); i++) {
    c = substr($0, i, 1)
    if (p = index(low, c)) c = substr(low, (p - 1 + n) % 26 + 1, 1)
    else if (p = index(up, c)) c = substr(up, (p - 1 + n) % 26 + 1, 1)
    result = result c
  }
  print result
}'
EOF
