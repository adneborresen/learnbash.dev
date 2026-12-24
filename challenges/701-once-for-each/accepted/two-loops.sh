cat > ~/post.sh <<'EOF'
#!/bin/bash
cd ~/branches
for b
do cp ../notice.txt "$b"
done
for b in "$@"; do echo Posted: "$b"; done
EOF
