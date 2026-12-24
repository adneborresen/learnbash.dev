cat > ~/keep <<'EOF'
#!/bin/bash
copy=$1.$(date +%F)
set -o noclobber
cat "$1" > "$copy" && echo "$copy"
EOF
