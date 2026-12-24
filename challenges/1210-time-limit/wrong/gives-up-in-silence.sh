cat > ~/delivery-times.sh <<'EOF'
#!/bin/bash
for supplier in lund rossi tanaka okafor; do
  timeout 3 ~/ask-supplier.sh "$supplier"
done
EOF
