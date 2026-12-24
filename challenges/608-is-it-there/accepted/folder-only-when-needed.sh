cat > ~/archive.sh <<'EOF'
#!/bin/bash
if [ -f "$1" ]
then
  [ -d "$HOME/archive" ] || mkdir "$HOME/archive"
  cp "$1" "$HOME/archive/$1"
  echo "Archived: $1"
else
  echo "Not a file: $1"
fi
EOF
