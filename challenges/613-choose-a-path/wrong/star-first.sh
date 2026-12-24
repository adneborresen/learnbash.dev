cat > ~/shop.sh <<'EOF'
#!/bin/bash
case $1 in
  *) echo "Unknown command: $1" >&2; exit 1 ;;
  open) echo open > ~/website/state.txt; echo "The shop is open." ;;
  close | closed) echo closed > ~/website/state.txt; echo "The shop is closed." ;;
  state) cat ~/website/state.txt ;;
esac
EOF
