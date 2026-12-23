sudo useradd -m -s /bin/bash -G fair nadia
sudo gpasswd -a tomasz fair
sudo chown -R lucia:fair /srv/fair
sudo chmod -R 2770 /srv/fair
sudo bash -c 'echo "chmod g+w \"\$note\" 2> /dev/null" >> /srv/fair/new-note.sh'
