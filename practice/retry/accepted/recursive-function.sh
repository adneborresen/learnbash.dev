cat > ~/retry <<'EOF'
#!/bin/bash
usage() { echo "Usage: $0 TIMES COMMAND..." >&2; exit 2; }
attempt() { # attempt LEFT PAUSE COMMAND...
  local left=$1 pause=$2 status=0
  shift 2
  "$@" || status=$?
  ((status == 0 || left == 1)) && { ((status == 0)) || echo "Giving up: $1" >&2; return "$status"; }
  echo "$1 failed with $status, next attempt in $pause s" >&2
  sleep "$pause"
  attempt $((left - 1)) $((pause * 2)) "$@"
}
[ "$1" -ge 1 ] 2> /dev/null && [ -n "$2" ] || usage
attempt "$1" 1 "${@:2}"
EOF
