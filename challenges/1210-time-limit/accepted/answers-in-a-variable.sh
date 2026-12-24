cat > ~/delivery-times.sh <<'EOF'
#!/bin/bash
all_well=true
ask() {
  local answer status
  answer=$(timeout 3s ~/ask-supplier.sh "$1")
  status=$?
  if [ $status -eq 0 ]; then
    echo "$answer"
    return
  fi
  all_well=false
  if [ $status -eq 124 ]; then echo "$1: no answer"; else echo "$1: failed"; fi
}
for s in lund rossi tanaka okafor; do ask "$s"; done
if ! $all_well; then exit 1; fi
EOF
