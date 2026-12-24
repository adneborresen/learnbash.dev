cat > ~/unit-price.sh <<'EOF'
#!/bin/bash
price=$(bc << END
scale=2
$1/$2
END
)
echo "$price EUR each"
EOF
