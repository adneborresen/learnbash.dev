cat > ~/deploy.sh <<'EOF'
#!/bin/bash
set -euo pipefail
shopt -s nullglob
usage="Usage: ./deploy.sh FOLDER | --back"
base=$HOME/site
fail() { echo "$1" >&2; exit "${2:-1}"; }

switch() {
  ln -s "$base/releases/$1" "$base/.next"
  mv -T "$base/.next" "$base/current"
  echo "Live: release $1"
}

(( $# == 1 )) || fail "$usage" 2
case $1 in
  --back)
    [ -L "$base/current" ] || fail "Nothing is live."
    now=$(basename "$(readlink -f "$base/current")")
    for (( n = now - 1; n > 0; n-- )); do
      if [ -d "$base/releases/$n" ]; then switch "$n"; exit; fi
    done
    fail "Release $now is the oldest one."
    ;;
  *)
    [ -d "$1" ] || fail "$usage" 2
    n=0
    for release in "$base"/releases/*/; do
      release=$(basename "$release")
      (( release <= n )) || n=$release
    done
    n=$((n + 1))
    target=$base/releases/$n
    trap '[ "$(readlink -f "$base/current")" = "$target" ] || rm -rf "$target"' EXIT
    mkdir -p "$target"
    rsync -a "$1/" "$target/" || fail "Copying has failed."
    "$HOME/check-site.sh" "$target" || fail "The check has failed."
    switch "$n"
    ;;
esac
EOF
chmod +x ~/deploy.sh
