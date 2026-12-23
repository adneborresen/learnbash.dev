cat > ~/post.sh <<'EOF'
#!/bin/bash
for branch in "$@"; do
  cp ~/notice.txt ~/branches/"$branch"/
  echo "Posted: $branch"
done
EOF
./post.sh lyon porto leeds
./post.sh "the hague" cork
