cat > ~/shop.sh <<'EOF'
#!/bin/bash
case $1 in
  open)
    echo open > ~/website/state.txt
    echo "The shop is open."
    ;;
  close | closed)
    echo closed > ~/website/state.txt
    echo "The shop is closed."
    ;;
  state)
    cat ~/website/state.txt
    ;;
  *)
    echo "Unknown command: $1" >&2
    exit 1
    ;;
esac
EOF
./shop.sh open
./shop.sh state
./shop.sh clsoe
