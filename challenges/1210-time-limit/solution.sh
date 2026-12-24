cat > ~/delivery-times.sh <<'EOF'
#!/bin/bash
# Prints how long each supplier needs for a delivery at the moment.
result=0
for supplier in lund rossi tanaka okafor; do
  timeout 3 ~/ask-supplier.sh "$supplier"
  case $? in
    0) ;;
    124) echo "$supplier: no answer"; result=1 ;;
    *) echo "$supplier: failed"; result=1 ;;
  esac
done
exit $result
EOF
./delivery-times.sh
