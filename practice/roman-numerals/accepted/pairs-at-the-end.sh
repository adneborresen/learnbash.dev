cat > ~/roman.sh <<'EOF'
#!/bin/bash
n=$(echo "$1" | sed 's/^0*//')
case $n in
  "" | *[!0-9]* | [4-9]??? | ?????*) echo "Not possible: $1" >&2; exit 1 ;;
esac
r=$(printf 'I%.0s' $(seq "$n") | sed 's/I\{1000\}/M/g; s/I\{500\}/D/g; s/I\{100\}/C/g; s/I\{50\}/L/; s/I\{10\}/X/g; s/I\{5\}/V/')
echo "$r" | sed 's/DCCCC/CM/; s/CCCC/CD/; s/LXXXX/XC/; s/XXXX/XL/; s/VIIII/IX/; s/IIII/IV/'
EOF
