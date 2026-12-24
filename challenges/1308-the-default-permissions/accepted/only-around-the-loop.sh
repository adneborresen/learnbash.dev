cat > ~/save-applications.sh <<'EOF'
#!/bin/bash
folder=~/applications/$1
(
  umask 0077
  mkdir -p "$folder"
  for mail in ~/mailbox/*.eml; do
    text=$(~/plain-text.sh "$mail")
    name=$(basename "$mail" .eml)
    echo "$text" > "$folder/$name.txt"
  done
)
EOF
