cat >> ~/.bashrc <<'EOF'

# My own settings
PATH="$HOME/bin:$PATH"
export TEAM="Night shift"
alias low='sort -n ~/stock.txt | head -n 5'
EOF
mkdir ~/plans/week-{01..26}
bash
rota
low
