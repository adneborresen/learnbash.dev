cat >> ~/.bashrc <<'EOF'
PATH="$HOME/bin:$PATH"
TEAM="Night shift"
alias low='sort -n ~/stock.txt | head -n 5'
EOF
mkdir ~/plans/week-{01..26}
