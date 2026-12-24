cat > ~/post.sh <<'EOF'
#!/bin/bash
for name in "$@"
do
    cp ~/notice.txt "$HOME/branches/$name/notice.txt" && echo "Posted: $name"
done
EOF
