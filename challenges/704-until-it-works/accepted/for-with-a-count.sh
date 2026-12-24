cat > ~/wake-terminal.sh <<'EOF'
#!/bin/bash
for i in {1..5}; do
  ./call-terminal.sh > /dev/null && { echo "Answered at call $i."; exit; }
done
echo "No answer after 5 calls." 1>&2
exit 1
EOF
