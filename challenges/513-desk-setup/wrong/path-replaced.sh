cat >> ~/.bashrc <<'EOF'
export TEAM="Night shift"
alias low='sort -n ~/stock.txt | head -n 5'
PATH="$HOME/bin"
EOF
mkdir ~/plans/week-{01..26}
