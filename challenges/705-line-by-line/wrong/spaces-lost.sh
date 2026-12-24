cat > ~/show.sh <<'EOF'
#!/bin/bash
while read -r line || [[ -n $line ]]; do
  ~/show-line.sh "$line"
done < "$1"
EOF
