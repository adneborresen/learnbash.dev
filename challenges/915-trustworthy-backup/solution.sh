cat > ~/backup.sh <<'EOF'
#!/bin/bash
# Keeps a complete copy of a folder in ~/backups: ./backup.sh FOLDER
set -euo pipefail

if (( $# != 1 )) || [ ! -d "$1" ]; then
  echo "Usage: $0 FOLDER" >&2
  exit 2
fi
folder=${1%/}
name=${folder##*/}
files=("$folder"/*)

# Collect everything in a scratch folder first.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -- "${files[@]}" "$work"/

# Only now that all files are there, replace the old backup.
mkdir -p ~/backups
rm -rf ~/backups/"$name"
mv -- "$work" ~/backups/"$name"
echo "Backup complete: ${#files[@]} files"
EOF
chmod +x ~/backup.sh
./backup.sh invoices
./backup.sh contracts
ls ~/backups ~/backups/*
