cp ~/.bashrc ~/.bashrc.old
echo 'export PATH=$PATH:~/bin' >> ~/.bashrc
echo "TEAM='Night shift'" >> ~/.bashrc
echo 'export TEAM' >> ~/.bashrc
echo "alias low='sort -n /home/learner/stock.txt | head -5'" >> ~/.bashrc
cd plans
mkdir week-0{1..9} week-{10..26}
