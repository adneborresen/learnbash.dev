cat > ~/clear-labels.sh <<'EOF'
#!/bin/bash
folder=$HOME/label-queue
[ -d "$folder" ] || { echo "No folder $folder" >&2; exit 1; }
rm "$folder"/*.txt && echo "Label queue is empty."
EOF
