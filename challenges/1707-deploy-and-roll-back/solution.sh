cat > ~/deploy.sh <<'EOF'
#!/bin/bash
# Puts a new version of the website live, or goes back to the one before:
# deploy.sh FOLDER | --back
usage() {
  echo "Usage: $0 FOLDER | --back" >&2
  exit 2
}
[ $# -eq 1 ] || usage

mkdir -p ~/site/releases
numbers() { ls ~/site/releases | sort -n; }

# go_live NUMBER: -n replaces the link itself instead of going into the folder behind it
go_live() {
  ln -sfn "releases/$1" ~/site/current
  echo "Live: release $1"
}

if [ "$1" = --back ]; then
  live=$(readlink ~/site/current)
  live=${live##*/}
  previous=$(numbers | awk -v live="$live" '$1 < live' | tail -n 1)
  if [ -z "$previous" ]; then
    echo "There is no release before release $live." >&2
    exit 1
  fi
  go_live "$previous"
  exit 0
fi

[ -d "$1" ] || usage
number=$(( $(numbers | tail -n 1) + 1 ))
new=~/site/releases/$number
if ! cp -r -- "$1" "$new" || ! ~/check-site.sh "$new"; then
  rm -rf "$new"
  echo "Not live: something is wrong with $1. Nothing has changed." >&2
  exit 1
fi
go_live "$number"
EOF
chmod +x ~/deploy.sh
./deploy.sh winter-site
./deploy.sh "spring site"
cat ~/site/current/index.html
./deploy.sh --back
cat ~/site/current/index.html
