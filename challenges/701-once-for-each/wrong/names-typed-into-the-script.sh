cat > ~/post.sh <<'EOF'
#!/bin/bash
for branch in lyon porto leeds; do
  cp ~/notice.txt ~/branches/$branch/
  echo "Posted: $branch"
done
EOF
