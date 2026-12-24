# The program that ends a slow one stays in the background for 3 seconds, after the script itself has ended.
cat > ~/delivery-times.sh <<'EOF'
#!/bin/bash
result=0
for supplier in lund rossi tanaka okafor; do
  ~/ask-supplier.sh "$supplier" &
  pid=$!
  (sleep 3; kill "$pid") 2> /dev/null &
  wait "$pid"
  status=$?
  if [ $status -gt 128 ]; then
    echo "$supplier: no answer"
    result=1
  elif [ $status != 0 ]; then
    echo "$supplier: failed"
    result=1
  fi
done
exit $result
EOF
