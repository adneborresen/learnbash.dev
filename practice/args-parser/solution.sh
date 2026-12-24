cat > ~/join.sh <<'EOF'
#!/bin/bash
# Usage: ./join.sh [-v] [-o FILE | --output=FILE] [--] FILE...
die() {
  echo "join.sh: $1" >&2
  echo "Usage: ./join.sh [-v] [-o FILE | --output=FILE] [--] FILE..." >&2
  exit 2
}

# First understand everything ...
output=""
verbose=""
files=()
while (($# > 0)); do
  case $1 in
    -o)
      (($# >= 2)) || die "-o needs a file name"
      output=$2
      shift
      ;;
    --output=*) output=${1#*=} ;;
    -v) verbose=yes ;;
    --)
      shift
      files+=("$@")
      break
      ;;
    -*) die "Unknown option: $1" ;;
    *) files+=("$1") ;;
  esac
  shift
done

# ... then check it ...
((${#files[@]} > 0)) || die "No files to join"
for file in "${files[@]}"; do
  [ -r "$file" ] && [ ! -d "$file" ] || die "Can't read $file"
done

# ... and only then do it.
[ -z "$output" ] || exec > "$output"
for file in "${files[@]}"; do
  [ -z "$verbose" ] || echo "Adding $file" >&2
  cat -- "$file"
done
EOF
./join.sh intro.txt "part 1.txt" -v -o book.txt
cat book.txt
./join.sh intro.txt -x
