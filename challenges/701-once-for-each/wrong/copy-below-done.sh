cat > ~/post.sh <<'EOF'
#!/bin/bash
for branch in "$@"; do
  echo "Posted: $branch"
done
cp ~/notice.txt ~/branches/"$branch"/
EOF
