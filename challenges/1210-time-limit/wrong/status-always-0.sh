cat > ~/delivery-times.sh <<'EOF'
#!/bin/bash
for supplier in lund rossi tanaka okafor; do
  timeout 3 ~/ask-supplier.sh "$supplier"
  case $? in
    0) ;;
    124) echo "$supplier: no answer" ;;
    *) echo "$supplier: failed" ;;
  esac
done
EOF
