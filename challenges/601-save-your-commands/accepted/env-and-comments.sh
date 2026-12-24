cat > ~/evening.sh <<'EOF'
#!/usr/bin/env bash
# What is still in the warehouse?

echo "Still waiting:"
grep -c waiting /home/learner/orders.txt

echo "First in line:"
grep -m 1 waiting /home/learner/orders.txt
EOF
chmod +x ~/evening.sh
