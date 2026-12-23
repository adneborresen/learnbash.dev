# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > shipped.txt <<'EOF'
4690 Lindqvist
4698 Banda
4703 O'Neill
4711 Nair
4712 Moreau
EOF
cat > packing.txt <<'EOF'
4711 Nair
4712 Moreau
4725 Yilmaz
4731 Kowalska
EOF
cat > order.sh <<'EOF'
#!/bin/bash
if grep "^$1 " ~/shipped.txt > /dev/null; then
  echo "Order $1 has shipped."
fi
EOF
chmod 755 order.sh
keep shipped.txt packing.txt
fix_owner
