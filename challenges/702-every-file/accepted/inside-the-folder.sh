cat > ~/add-returns.sh <<'EOF'
#!/bin/bash
cd ~/new-products
for text in *.txt
do
  [[ -e $text ]] && echo "Free returns within 30 days." >> "$text"
done
EOF
