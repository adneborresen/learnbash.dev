# The answers come in any order.
cat > ~/delivery-times.sh <<'EOF'
#!/bin/bash
ask() {
  timeout 3 ~/ask-supplier.sh "$1"
  case $? in
    0) return 0 ;;
    124) echo "$1: no answer" ;;
    *) echo "$1: failed" ;;
  esac
  return 1
}
pids=()
for supplier in lund rossi tanaka okafor; do
  ask "$supplier" &
  pids+=($!)
done
result=0
for pid in "${pids[@]}"; do
  wait "$pid" || result=1
done
exit $result
EOF
