cat > ~/show.sh <<'EOF'
#!/bin/bash
while IFS= read line || [[ -n $line ]]; do
  ~/show-line.sh "$line"
done < "$1"
EOF
