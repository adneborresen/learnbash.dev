cp /etc/hosts new-hosts
printf '\n# new, from Monday in the DNS\n127.0.0.44\tstock.test\n' >> new-hosts
sudo cp new-hosts /etc/hosts
