cat > ~/parcel.sh <<'EOF'
#!/bin/bash
weight=$1
people="two people"
((weight <= 20)) && people="one person"
echo "$weight kg: $people"
EOF
