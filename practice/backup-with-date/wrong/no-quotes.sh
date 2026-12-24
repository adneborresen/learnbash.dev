cat > ~/keep <<'EOF'
#!/bin/bash
copy=$1.$(date +%F)
if [ -e $copy ]; then
  echo "Already there: $copy" >&2
  exit 1
fi
cp $1 $copy && echo $copy
EOF
