cat > ~/roman.sh <<'EOF'
#!/bin/bash
if [[ ! $1 =~ ^0*[0-3]?[0-9]{1,3}$ ]] || ((10#$1 == 0)); then
  echo "I need a number from 1 to 3999." >&2
  exit 1
fi
printf -v n '%04d' "$((10#$1))"
thousands=("" M MM MMM)
hundreds=("" C CC CCC CD D DC DCC DCCC CM)
tens=("" X XX XXX XL L LX LXX LXXX XC)
ones=("" I II III IV V VI VII VIII IX)
echo "${thousands[${n:0:1}]}${hundreds[${n:1:1}]}${tens[${n:2:1}]}${ones[${n:3:1}]}"
EOF
