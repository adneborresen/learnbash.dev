cp ~/.bashrc ~/.bashrc.old
echo "alias incoming='cd ~/shop/warehouse/deliveries/incoming'" > ~/new-line.txt
cat ~/new-line.txt ~/.bashrc.old > ~/.bashrc
