cat > ~/deploy.sh <<'EOF'
#!/bin/bash
set -eu
site=$HOME/site
case "${1-}" in
  --back)
    live=$(readlink "$site/current")
    live=${live#releases/}
    n=$(find "$site/releases" -mindepth 1 -maxdepth 1 -printf '%f\n' |
      awk -v live="$live" '$1 + 0 < live + 0 && $1 + 0 > best { best = $1 } END { print best }')
    if [ -z "$n" ]; then echo "Nothing before $live" >&2; exit 1; fi
    ;;
  *)
    if [ $# -ne 1 ] || [ ! -d "$1" ]; then echo "Usage: $0 FOLDER | --back" >&2; exit 2; fi
    mkdir -p "$site/releases"
    work=$(mktemp -d "$site/new.XXXXXX")
    trap 'rm -rf "$work"' EXIT
    cp -r "$1" "$work/release" || exit 1
    ~/check-site.sh "$work/release" || exit 1 # it says itself what is wrong
    n=$(($(ls "$site/releases" | sort -rn | head -n 1) + 1))
    mv "$work/release" "$site/releases/$n"
    ;;
esac
ln -s "releases/$n" "$site/next"
mv -T "$site/next" "$site/current"
echo "Live: release $n"
EOF
chmod +x ~/deploy.sh
