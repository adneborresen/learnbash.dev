cat > ~/preview.sh <<'EOF'
#!/bin/bash
cp "$1" "${1%/*}/small-${1##*/}" && echo "Made small-${1##*/} in ${1%/*}"
EOF
