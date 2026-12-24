cat > ~/fizzbuzz.sh <<'EOF'
#!/bin/bash
# seq complains about words, but not about 3.5
set -o pipefail
seq "$1" | awk '{ w = ($1 % 3 ? "" : "Fizz") ($1 % 5 ? "" : "Buzz"); print w == "" ? $1 : w }'
EOF
