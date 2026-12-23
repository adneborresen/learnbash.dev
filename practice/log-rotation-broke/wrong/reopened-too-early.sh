sed -i 's|^for n in|~/bin/orders reopen; sleep 3\n&|' ~/bin/rotate-logs
~/bin/orders reopen
