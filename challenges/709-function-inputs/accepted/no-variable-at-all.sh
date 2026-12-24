cat > ~/picking-list.sh <<'EOF'
#!/bin/bash
show_shelf() {
  echo "$1: shelf $(grep "^$1;" ~/shelves.txt | cut -d ";" -f 2)"
}
step=0
for item in "$@"; do
  ((step++))
  echo "Step $step"
  show_shelf "$item"
done
EOF
