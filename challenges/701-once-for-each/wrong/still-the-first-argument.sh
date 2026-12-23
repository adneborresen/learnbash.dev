cat > ~/post.sh <<'EOF'
#!/bin/bash
for branch in "$@"; do
  cp ~/notice.txt ~/branches/"$1"/
  echo "Posted: $branch"
done
EOF
