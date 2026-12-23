cat > ~/delivery-times.sh <<'EOF'
#!/bin/bash
result=0
for supplier in lund rossi tanaka okafor; do
  timeout 3 ~/ask-supplier.sh "$supplier"
  if [ $? -eq 124 ]; then
    echo "$supplier: no answer"; result=1
  elif [ $? -ne 0 ]; then
    echo "$supplier: failed"; result=1
  fi
done
exit $result
EOF
