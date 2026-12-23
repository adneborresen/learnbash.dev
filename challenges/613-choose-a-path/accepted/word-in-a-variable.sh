cat > ~/shop.sh <<'EOF'
#!/bin/bash
case "$1" in
state) cat ~/website/state.txt; exit ;;
open) state=open ;;
close) state=closed ;;
closed) state=closed ;;
*) echo "Unknown command: $1" > /dev/stderr; exit 1
esac
echo "$state" > ~/website/state.txt
echo "The shop is $state."
EOF
