cat > ~/roman.sh <<'EOF'
#!/bin/bash
n=$(echo "$1" | sed 's/^0*//')
case $n in
  "" | *[!0-9]* | [4-9]??? | ?????*) echo "Not possible: $1" >&2; exit 1 ;;
esac
r=$(printf 'I%.0s' $(seq "$n") | sed 's/IIIIIIIIII/X/g; s/XXXXXXXXXX/C/g; s/CCCCCCCCCC/M/g')
echo "$r" | sed 's/CCCCC/D/; s/XXXXX/L/; s/IIIII/V/' |
  sed 's/DCCCC/CM/; s/CCCC/CD/; s/LXXXX/XC/; s/XXXX/XL/; s/VIIII/IX/; s/IIII/IV/'
EOF
