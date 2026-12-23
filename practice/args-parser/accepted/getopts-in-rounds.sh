cat > ~/join.sh <<'EOF'
#!/bin/bash
fail() { echo "join: $*" >&2; exit 2; }
names=() v= o=
while [ $# -gt 0 ]; do
  OPTIND=1
  while getopts ':o:v-:' opt; do
    case $opt in
      o) o=$OPTARG ;;
      v) v=1 ;;
      -) [[ $OPTARG == output=* ]] || fail "unknown option --$OPTARG"; o=${OPTARG#output=} ;;
      :) fail "option -$OPTARG needs a value" ;;
      *) fail "unknown option -$OPTARG" ;;
    esac
  done
  last=${*:OPTIND-1:1}
  shift $((OPTIND - 1))
  if [ "$OPTIND" -gt 1 ] && [ "$last" = -- ]; then names+=("$@"); break; fi
  [ $# -eq 0 ] || { names+=("$1"); shift; }
done
[ ${#names[@]} -gt 0 ] || fail "no files"
for n in "${names[@]}"; do [ -r "$n" ] || fail "cannot read $n"; done
[ -z "$o" ] || exec > "$o"
for n in "${names[@]}"; do [ -z "$v" ] || echo "Adding $n" >&2; cat -- "$n"; done
EOF
