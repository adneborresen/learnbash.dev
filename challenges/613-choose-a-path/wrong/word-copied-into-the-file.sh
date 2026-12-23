cat > ~/shop.sh <<'EOF'
#!/bin/bash
case $1 in
  open | close | closed) echo "$1" > ~/website/state.txt; echo "The shop is $1." ;;
  state) cat ~/website/state.txt ;;
  *) echo "Unknown command: $1" >&2; exit 1 ;;
esac
EOF
