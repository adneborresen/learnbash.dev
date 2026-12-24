cat > ~/delivery-times.sh <<'EOF'
#!/bin/bash
for supplier in lund rossi tanaka okafor; do
  echo "$supplier"
done | timeout 3 xargs -n 1 ~/ask-supplier.sh
EOF
