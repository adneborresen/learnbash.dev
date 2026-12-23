cat > ~/picking-list.sh <<'EOF'
#!/bin/bash
show_shelf() {
  number=$(grep "^$1;" ~/shelves.txt | cut -d ";" -f 2)
  echo "$1: shelf $number"
  unset number
}
step=1
for product in "$@"; do
  echo "Step $step"
  show_shelf "$product"
  step=$((step + 1))
done
EOF
