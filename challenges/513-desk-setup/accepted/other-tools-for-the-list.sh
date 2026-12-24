cat >> ~/.bashrc <<'EOF'
export PATH="/home/learner/bin:$PATH" TEAM=Night\ shift
low() { sort -nr ~/stock.txt | tail -n 5 | sort -n; }
EOF
mkdir plans/week-{0,1}{1..9} plans/week-{10,20} plans/week-2{1..6}
