cat > ~/delivery-times.sh <<'EOF'
#!/bin/bash
result=0
for supplier in lund rossi tanaka okafor; do
  timeout 3 ~/ask-supplier.sh "$supplier" || { echo "$supplier: no answer"; result=1; }
done
exit $result
EOF
