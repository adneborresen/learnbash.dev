cat > ~/join.sh <<'EOF'
#!/bin/bash
target=/dev/stdout expect= only_files= loud=0 list=()
for arg in "$@"; do
  if [ -n "$expect" ]; then target=$arg expect=; continue; fi
  if [ -n "$only_files" ]; then list+=("$arg"); continue; fi
  if [ "$arg" = -- ]; then only_files=1
  elif [ "$arg" = -v ]; then loud=1
  elif [ "$arg" = -o ]; then expect=1
  elif [[ $arg == --output=* ]]; then target=${arg#--output=}
  elif [[ $arg == -* ]]; then echo "I don't know $arg" >&2; exit 2
  else list+=("$arg"); fi
done
[ -z "$expect" ] || { echo "Where to? The name of the output file is missing" >&2; exit 2; }
[ "${#list[@]}" -gt 0 ] || { echo "Nothing to do" >&2; exit 2; }
for f in "${list[@]}"; do [ -f "$f" ] || { echo "$f: not found" >&2; exit 2; }; done
{
  for f in "${list[@]}"; do
    [ $loud = 0 ] || echo "Adding $f" >&2
    cat < "$f"
  done
} > "$target"
EOF
