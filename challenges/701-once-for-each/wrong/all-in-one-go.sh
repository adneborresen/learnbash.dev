cat > ~/post.sh <<'EOF'
#!/bin/bash
cp ~/notice.txt ~/branches/"$@"/
echo "Posted: $@"
EOF
