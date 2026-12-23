cat > ~/slip.sh <<'EOF'
#!/bin/bash
# Prints the packing slip of one order: ./slip.sh 1041
order=$1
scratch=$(mktemp) || exit 1
grep "^$order " ~/orders.txt | cut -d " " -f 2- | sort > "$scratch"
~/print-slip "$order" "$scratch"
rm "$scratch"
EOF
./slip.sh 1041
cat ~/slips/1041.txt
