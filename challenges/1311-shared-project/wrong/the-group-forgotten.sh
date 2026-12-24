sudo useradd -m -s /bin/bash -G fair nadia
sudo usermod -aG fair tomasz
sudo find /srv/fair -type d -exec chmod 2770 {} +
sudo find /srv/fair -type f -exec chmod 660 {} +
sudo chmod 770 /srv/fair/new-note.sh
sudo sed -i '2i umask 007' /srv/fair/new-note.sh
