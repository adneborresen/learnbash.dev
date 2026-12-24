id tomasz
sudo ls -lR /srv/fair
sudo useradd -m -s /bin/bash -G fair nadia
sudo usermod -aG fair tomasz
sudo chown -R :fair /srv/fair
sudo find /srv/fair -type d -exec chmod 2770 {} +
sudo find /srv/fair -type f -exec chmod 660 {} +
sudo chmod 770 /srv/fair/new-note.sh
sudo sed -i '2i umask 007' /srv/fair/new-note.sh
sudo -u nadia /srv/fair/new-note.sh hall "The hall opens at 7."
sudo -u tomasz /srv/fair/new-note.sh hall "And closes at 6."
sudo ls -lR /srv/fair
