cat > ~/add-returns.sh <<'EOF'
#!/bin/bash
shopt -s nullglob
for f in "$HOME"/new-products/*.txt; do
  printf 'Free returns within 30 days.\n' | tee -a "$f"
done
EOF
