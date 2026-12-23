sudo useradd -m -s /bin/bash -G fair nadia
sudo usermod -aG fair tomasz
sudo chown -R :fair /srv/fair
sudo chmod -R u=rwX,g=rwX,o=rX /srv/fair
sudo find /srv/fair -type d -exec chmod g+s {} +
sudo sed -i '2i umask 007' /srv/fair/new-note.sh
